import { randomUUID } from 'node:crypto';
import { Lesson } from '@prisma/client';
import { z } from 'zod';
import { Area, missing, Tx } from './access';
import { answer, Plan, Slot, transition } from './contracts';
import { checkHours, conflict, elapsed, localDiff, slot } from './rules';

async function available(tx: Tx, workspaceId: string, when: ReturnType<typeof slot>, ignore: string[] = []) {
  const hours = await tx.availability.findUnique({ where: { workspaceId } });
  checkHours(hours, when.startsAt, when.endsAt);
  const gap = (hours?.gap ?? 0) * 60000;
  const clash = await tx.lesson.findFirst({
    where: {
      workspaceId,
      id: { notIn: ignore },
      status: { in: ['planned', 'active', 'completed'] },
      startsAt: { lt: new Date(+when.endsAt + gap) },
      endsAt: { gt: new Date(+when.startsAt - gap) },
    },
    select: { id: true },
  });
  if (clash) conflict('UNAVAILABLE');
}

async function create(
  tx: Tx,
  data: Pick<Lesson, 'workspaceId' | 'studentId' | 'pricing' | 'rate'>,
  input: Slot,
  extra: { seriesId?: string; originalId?: string } = {},
  offset = 0,
) {
  const when = slot(input, offset);
  const { workspaceId, studentId, pricing, rate } = data;
  await available(tx, workspaceId, when);
  return tx.lesson.create({
    data: { workspaceId, studentId, pricing, rate, ...when, ...extra },
    select: { id: true },
  });
}

export async function planLessons(tx: Tx, area: Area, input: Plan) {
  if (
    !(await tx.student.findFirst({ where: { ...area.student, id: input.studentId }, select: { id: true } }))
  )
    missing();
  const seriesId = input.count > 1 ? randomUUID() : undefined;
  const first = await create(tx, { ...input, workspaceId: area.workspaceId }, input, { seriesId });
  for (let i = 1; i < input.count; i++) {
    await create(
      tx,
      { ...input, workspaceId: area.workspaceId },
      input,
      { seriesId },
      i * input.intervalWeeks * 604800000,
    );
  }
  return first;
}

export async function changeLesson(tx: Tx, lesson: Lesson, input: z.infer<typeof transition>) {
  const { id, status, seriesId, workspaceId } = lesson;
  const { action } = input;
  const now = new Date();
  if (input.action === 'undoStart') {
    if (status !== 'active') conflict();
    await tx.lesson.update({
      where: { id },
      data: { status: 'planned', runningSince: null, elapsedMs: 0, version: { increment: 1 } },
    });
    return { id };
  }
  if (input.action === 'noteVisibility') {
    const note = await tx.lessonNote.findFirst({
      where: { id: input.noteId, lessonId: id },
      select: { visibility: true },
    });
    if (!note) missing();
    // A shared note must be withdrawn before choosing a new audience.
    if ((note.visibility === 'private') === (input.visibility === 'private')) conflict();
    await tx.lessonNote.update({
      where: { id: input.noteId },
      data: { visibility: input.visibility },
    });
    await tx.lesson.update({ where: { id }, data: { version: { increment: 1 } } });
    return { id };
  }
  if (input.action === 'price') {
    if (status !== 'planned' && status !== 'active') conflict();
    await tx.lesson.update({
      where: { id },
      data: { pricing: input.pricing, rate: input.rate, version: { increment: 1 } },
    });
    return { id };
  }
  if (input.action === 'makeup') {
    if (
      !['cancelled', 'postponed'].includes(status) ||
      (await tx.lesson.findUnique({ where: { originalId: id } }))
    )
      conflict();
    return create(tx, lesson, input, { originalId: id });
  }
  if ('scope' in input) {
    if (status !== 'planned') conflict();
    const group = input.scope !== 'one' && seriesId;
    const targets = group
      ? await tx.lesson.findMany({
          where: {
            workspaceId,
            seriesId: group,
            status: 'planned',
            // Earlier unrecorded lessons require an explicit individual decision.
            OR: [{ id }, { startsAt: { gte: now } }],
            ...(input.scope === 'following' && { startsAt: { gte: lesson.startsAt } }),
          },
          orderBy: { startsAt: 'asc' },
        })
      : [lesson];
    const ids = targets.map((item) => item.id);
    if (input.action === 'reschedule') {
      // All moved occurrences share one new series, independent of earlier lessons.
      const targetSeries = input.scope === 'following' && seriesId ? randomUUID() : group || null;
      for (const row of targets) {
        const when = slot(input, localDiff(row.startsAt, lesson.startsAt, lesson.zone));
        await available(tx, workspaceId, when, ids);
        await tx.lesson.update({
          where: { id: row.id },
          data: { ...when, version: { increment: 1 }, seriesId: targetSeries },
        });
        ids.splice(ids.indexOf(row.id), 1);
      }
    } else {
      await tx.lesson.updateMany({
        where: { id: { in: ids } },
        data: {
          status: action === 'cancel' ? 'cancelled' : 'postponed',
          version: { increment: 1 },
        },
      });
    }
    return { id };
  }
  if (action === 'start') {
    if (status !== 'planned' || (await tx.lesson.findFirst({ where: { workspaceId, status: 'active' } })))
      conflict();
  } else if (status !== 'active' || !!lesson.runningSince !== (action === 'pause')) conflict();
  await tx.lesson.update({
    where: { id },
    data: {
      version: { increment: 1 },
      status: 'active',
      runningSince: action === 'pause' ? null : now,
      elapsedMs: elapsed(lesson, now),
    },
  });
  return { id };
}

export async function respond(tx: Tx, area: Area, userId: string, id: string, input: z.infer<typeof answer>) {
  const row = await tx.lessonRequest.findFirst({
    where: {
      id,
      student: area.student,
      ...(!area.teacher && { authorId: userId }),
    },
  });
  if (!row) missing();
  if (row.status !== (area.teacher ? 'pending' : 'proposed')) conflict();
  if (input.action === 'propose') {
    const { zone, minutes, startsAt } = input;
    await available(tx, area.workspaceId, slot({ ...input, location: '', online: false }));
    await tx.lessonRequest.update({ where: { id }, data: { zone, minutes, startsAt, status: 'proposed' } });
    return { id };
  }
  const accept = input.action === 'accept';
  await tx.lessonRequest.update({ where: { id }, data: { status: accept ? 'accepted' : 'rejected' } });
  if (!accept) return { id };
  return create(
    tx,
    { ...row, pricing: 'free', rate: 0 },
    { ...row, startsAt: row.startsAt.toISOString(), online: false, location: '' },
  );
}
