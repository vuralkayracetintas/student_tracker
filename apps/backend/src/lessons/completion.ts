import { Lesson } from '@prisma/client';
import { Tx } from './access';
import { maxSeconds, Result } from './contracts';
import { effect, elapsed, conflict } from './rules';

export async function finish(tx: Tx, lesson: Lesson, input: Result) {
  const { id, studentId, version } = lesson;
  const reason = 'reason' in input && typeof input.reason === 'string' ? input.reason : null;
  const correcting = reason !== null;
  const now = new Date();
  const overdue = lesson.status === 'planned' && lesson.endsAt <= now;
  if (correcting ? lesson.status !== 'completed' : !overdue && lesson.status !== 'active') conflict();
  const measured = Math.floor(elapsed(lesson, now) / 1000);
  const manual = correcting || overdue || measured > maxSeconds;
  if (!manual && input.seconds !== undefined) conflict();
  const seconds = manual
    ? (input.seconds ?? (!input.attended && !input.chargeAbsent ? 0 : undefined))
    : measured;
  if (
    seconds === undefined ||
    (!correcting && manual && seconds === 0 && (input.attended || input.chargeAbsent))
  )
    conflict('DURATION_REQUIRED');
  const previous = await tx.lessonRevision.findFirst({
    where: { lessonId: id },
    orderBy: { version: 'desc' },
  });
  const { topic, evaluation, goal, attended } = input;
  const billable = attended || input.chargeAbsent;
  const { credits, amount } = effect(lesson, seconds, billable);
  const reverseCredits = -(previous?.credits ?? 0);
  const reverseAmount = -(previous?.amount ?? 0n);
  const debit = credits + reverseCredits;
  if (debit) {
    const updated = await tx.student.updateMany({
      where: { id: studentId, workspaceId: lesson.workspaceId, packageCredits: { gte: Math.max(0, debit) } },
      data: { packageCredits: { decrement: debit } },
    });
    if (!updated.count) conflict('PACKAGE_EMPTY');
  }
  await tx.lessonRevision.create({
    data: {
      lessonId: id,
      version: version + 1,
      seconds,
      topic,
      evaluation,
      goal,
      attended,
      billable,
      reason,
      credits,
      amount,
      reverseAmount,
      reverseCredits,
    },
  });
  await tx.lesson.update({
    where: { id },
    data: {
      status: 'completed',
      runningSince: null,
      elapsedMs: seconds * 1000,
      version: { increment: 1 },
    },
  });
  return { id };
}
