import { Role } from '@prisma/client';
import { Database } from '../auth/database';
import { Principal, digest } from '../auth/session';
import { access, Area, missing, Tx } from './access';
import { conflict } from './rules';

// Recheck authorization before replay. Keep the receipt and notification intent atomic.
export function writeCommand(
  db: Database,
  actor: Principal,
  event: string,
  input: { key: string },
  fn: (tx: Tx, area: Area) => Promise<{ id: string }>,
  roles: Role[] = ['teacher'],
  /** Decides alone who may write or replay, in place of the check of the stored result. */
  authorize?: (tx: Tx, area: Area) => Promise<void>,
) {
  return db.$transaction(
    async (tx) => {
      const area = await access(tx, actor, roles, true);
      await authorize?.(tx, area);
      const identity = { workspaceId: area.workspaceId, userId: actor.userId, key: input.key };
      const fingerprint = digest(JSON.stringify([area.role, event, input]));
      const receipt = await tx.lessonCommand.findUnique({ where: { workspaceId_userId_key: identity } });
      if (receipt) {
        if (receipt.fingerprint !== fingerprint) conflict('REQUEST_CONFLICT');
        if (!authorize && !area.teacher) {
          const { resultId: id } = receipt;
          const where = { id, student: area.student };
          const own = { where: { ...where, userId: actor.userId }, select: { id: true } };
          const found =
            (await tx.lessonRequest.findFirst({ where, select: { id: true } })) ??
            (await tx.lesson.findFirst({ where, select: { id: true } })) ??
            (await tx.recipient.findFirst({ where, select: { id: true } })) ??
            (await tx.studyItem.findFirst(own)) ??
            (await tx.focusSession.findFirst(own)) ??
            (await tx.mistake.findFirst(own)) ??
            (await tx.practiceExam.findFirst(own)) ??
            // A removed private entry leaves only its student to authorize the replay.
            (await tx.student.findFirst({ where: { ...area.student, id }, select: { id: true } }));
          if (!found) missing();
        }
        return { id: receipt.resultId };
      }
      const result = await fn(tx, area);
      await tx.lessonCommand.create({ data: { ...identity, event, fingerprint, resultId: result.id } });
      return result;
    },
    { timeout: 15000 },
  );
}
