import { FocusSession } from '@prisma/client';
import { Area, missing, Tx } from '../lessons/access';
import { elapsed } from '../lessons/rules';

const defaults = { minutes: 25, breakMinutes: 5, goal: 60 };
// Network and rounding delay allowed when a phone reports that its timer ended.
export const leeway = 5000;
export const shortest = 60000;

export function focused(row: Pick<FocusSession, 'minutes' | 'runningSince' | 'elapsedMs'>, now: Date) {
  return Math.min(row.minutes * 60000, elapsed(row, now));
}

/** The student must be linked now, and linked homework must belong to that record. */
export async function ownTarget(tx: Tx, area: Area, studentId: string, recipientId?: string) {
  const student = await tx.student.findFirst({
    where: { ...area.student, id: studentId },
    select: { id: true },
  });
  if (!student) missing();
  if (
    recipientId &&
    !(await tx.recipient.findFirst({ where: { id: recipientId, studentId }, select: { id: true } }))
  )
    missing();
}

/** Focus, mistakes and practice exams. Call only for the student who wrote them. */
export async function readPractice(
  tx: Tx,
  where: { workspaceId: string; studentId: string; userId: string },
  now: Date,
) {
  const plan = await tx.focusPlan.findFirst({
    where,
    select: { minutes: true, breakMinutes: true, goal: true },
  });
  const sessions = await tx.focusSession.findMany({
    where,
    orderBy: [{ startedAt: 'asc' }, { id: 'asc' }],
  });
  const mistakes = await tx.mistake.findMany({
    where,
    orderBy: [{ createdAt: 'desc' }, { id: 'asc' }],
    select: { id: true, title: true, text: true, solved: true, recipientId: true, createdAt: true },
  });
  const pictured = new Set(
    (await tx.mistake.findMany({ where: { ...where, image: { not: null } }, select: { id: true } })).map(
      (row) => row.id,
    ),
  );
  const exams = await tx.practiceExam.findMany({
    where,
    orderBy: [{ day: 'desc' }, { id: 'asc' }],
    select: { id: true, title: true, day: true, correct: true, wrong: true, blank: true, penalty: true },
  });
  const open = sessions.find((row) => !row.endedAt);
  return {
    focusPlan: plan ?? defaults,
    openFocus: open
      ? {
          id: open.id,
          minutes: open.minutes,
          seconds: Math.floor(focused(open, now) / 1000),
          running: !!open.runningSince,
          recipientId: open.recipientId,
        }
      : null,
    focus: sessions
      .filter((row) => row.endedAt)
      .map((row) => ({
        id: row.id,
        startedAt: row.startedAt,
        seconds: Math.floor(row.elapsedMs / 1000),
        completed: row.elapsedMs === row.minutes * 60000,
        recipientId: row.recipientId,
      })),
    mistakes: mistakes.map((row) => ({ ...row, hasImage: pictured.has(row.id) })),
    exams: exams.map((row) => ({ ...row, day: row.day.toISOString().slice(0, 10) })),
  };
}
