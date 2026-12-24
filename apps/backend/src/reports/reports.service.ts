import { Injectable } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { Database } from '../auth/database';
import { Principal } from '../auth/session';
import { areaZone, weekOfMonth } from '../finance/statement';
import { identity, readRecord } from '../learning/record';
import { access, missing, Tx } from '../lessons/access';
import { localDay } from '../lessons/rules';

@Injectable()
export class ReportsService {
  constructor(private readonly db: Database) {}

  /**
   * record is exactly what a linked guardian reads, so a shared PDF cannot hold
   * more than that. Everything else is for the teacher's own screen.
   */
  report(actor: Principal, id: string) {
    return this.db.$transaction(
      async (tx) => {
        const { workspaceId, student: scope } = await access(tx, actor, ['teacher']);
        const student = await tx.student.findFirst({ where: { ...scope, id }, select: identity });
        if (!student) missing();
        const guardian = {
          workspaceId,
          role: 'guardian',
          visible: { visibility: { in: ['guardian', 'both'] } },
        } satisfies Parameters<typeof readRecord>[1];
        return {
          record: await readRecord(tx, guardian, student, new Date()),
          remarks: await remarks(tx, workspaceId, id),
          focus: await focusMonths(tx, workspaceId, id),
        };
      },
      { isolationLevel: Prisma.TransactionIsolationLevel.RepeatableRead },
    );
  }
}

async function remarks(tx: Tx, workspaceId: string, studentId: string) {
  const lessons = await tx.lesson.findMany({
    where: { workspaceId, studentId, status: 'completed' },
    orderBy: [{ startsAt: 'desc' }, { id: 'asc' }],
    select: {
      id: true,
      startsAt: true,
      revisions: { orderBy: { version: 'desc' }, take: 1, select: { evaluation: true, goal: true } },
    },
  });
  return lessons.flatMap(({ id, startsAt, revisions: [result] }) =>
    result && (result.evaluation || result.goal)
      ? [{ lessonId: id, startsAt, evaluation: result.evaluation, goal: result.goal }]
      : [],
  );
}

/**
 * Weekly focus totals of the account linked now, or null without one. Sessions,
 * mistakes, practice exams, badges and the study plan stay with the student.
 */
async function focusMonths(tx: Tx, workspaceId: string, studentId: string) {
  const link = await tx.invitation.findFirst({
    where: {
      studentId,
      role: 'student',
      acceptedAt: { not: null },
      acceptedById: { not: null },
      revokedAt: null,
    },
    select: { acceptedById: true },
  });
  if (!link?.acceptedById) return null;
  const sessions = await tx.focusSession.findMany({
    where: { workspaceId, studentId, userId: link.acceptedById, endedAt: { not: null } },
    select: { startedAt: true, elapsedMs: true },
  });
  const zone = await areaZone(tx, workspaceId);
  const months = new Map<string, number[]>();
  for (const { startedAt, elapsedMs } of sessions) {
    const day = localDay(startedAt, zone);
    const month = day.slice(0, 7);
    const weeks = months.get(month) ?? [0, 0, 0, 0, 0];
    weeks[weekOfMonth(day)] += Math.floor(elapsedMs / 1000);
    months.set(month, weeks);
  }
  return [...months]
    .map(([month, weeks]) => ({ month, weeks }))
    .sort((a, b) => b.month.localeCompare(a.month));
}
