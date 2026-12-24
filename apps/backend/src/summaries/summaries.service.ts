import { Injectable } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { z } from 'zod';
import { Database } from '../auth/database';
import { Principal } from '../auth/session';
import { access, Area, missing, Tx } from '../lessons/access';
import { writeCommand } from '../lessons/command';
import { conflict } from '../lessons/rules';
import { hasPlus } from '../subscription/subscription.service';
import { summaryChange } from './contracts';

@Injectable()
export class SummariesService {
  constructor(private readonly db: Database) {}

  read(actor: Principal, id: string) {
    return this.db.$transaction(
      async (tx) => {
        const lesson = await completed(tx, await access(tx, actor, ['teacher']), id);
        const { summary, student, revisions, groupSubject, startsAt } = lesson;
        return {
          fullName: student.fullName,
          subject: groupSubject ?? student.subject,
          startsAt,
          plus: await hasPlus(tx, actor.userId),
          ...(summary ?? firstDraft(revisions[0])),
        };
      },
      { isolationLevel: Prisma.TransactionIsolationLevel.RepeatableRead },
    );
  }

  change(actor: Principal, id: string, input: z.infer<typeof summaryChange>) {
    return writeCommand(this.db, actor, 'summary/' + id, input, async (tx, area) => {
      const { summary } = await completed(tx, area, id);
      if ((summary?.version ?? 0) !== input.version) conflict();
      const shared = !!summary && summary.visibility !== 'private';
      if (input.action === 'revoke') {
        // Taking a text back never depends on a membership.
        if (!shared) conflict();
        await tx.lessonSummary.update({
          where: { lessonId: id },
          data: { visibility: 'private', version: { increment: 1 } },
        });
        return { id };
      }
      if (shared) conflict();
      if (!(await hasPlus(tx, actor.userId))) conflict('PLUS_REQUIRED');
      const data = {
        evaluation: input.evaluation,
        practice: input.practice,
        visibility: input.action === 'share' ? input.visibility : ('private' as const),
        version: input.version + 1,
      };
      await tx.lessonSummary.upsert({
        where: { lessonId: id },
        create: { lessonId: id, ...data },
        update: data,
      });
      return { id };
    });
  }
}

/** Starts from the teacher's own closing remarks. A text service can replace this later. */
function firstDraft(result?: { evaluation: string; goal: string }) {
  return {
    version: 0,
    evaluation: result?.evaluation ?? '',
    practice: result?.goal ?? '',
    visibility: 'private' as const,
  };
}

async function completed(tx: Tx, area: Area, id: string) {
  const lesson = await tx.lesson.findFirst({
    where: { id, workspaceId: area.workspaceId },
    select: {
      status: true,
      startsAt: true,
      groupSubject: true,
      student: { select: { fullName: true, subject: true } },
      summary: { omit: { lessonId: true } },
      revisions: { orderBy: { version: 'desc' }, take: 1, select: { evaluation: true, goal: true } },
    },
  });
  if (!lesson) missing();
  if (lesson.status !== 'completed') conflict();
  return lesson;
}
