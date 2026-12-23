import { Injectable } from '@nestjs/common';
import { Lesson, Prisma, Role } from '@prisma/client';
import { z } from 'zod';
import { Database } from '../auth/database';
import { Principal, digest } from '../auth/session';
import { access, Area, missing, Tx } from './access';
import * as c from './contracts';
import { conflict, elapsed } from './rules';
import { planLessons, changeLesson, respond } from './scheduling';
import { finish } from './completion';

const everyone: Role[] = ['teacher', 'student', 'guardian'];
const roster = { student: { select: { fullName: true, subject: true } } } as const;
function summary(row: Lesson & { student: { fullName: string; subject: string } }, now: Date) {
  const { id, studentId, student, startsAt, endsAt, zone, online, location, status } = row;
  return {
    id,
    studentId,
    ...student,
    startsAt,
    endsAt,
    zone,
    online,
    location,
    status,
    pending: endsAt <= now && (status === 'active' || status === 'planned'),
  };
}

@Injectable()
export class LessonsService {
  constructor(private readonly db: Database) {}

  private read<T>(actor: Principal, fn: (tx: Tx, area: Area) => Promise<T>) {
    return this.db.$transaction(async (tx) => fn(tx, await access(tx, actor, everyone)), {
      isolationLevel: Prisma.TransactionIsolationLevel.RepeatableRead,
    });
  }

  calendar(actor: Principal, from: Date, until = new Date(+from + 7 * 86400000)) {
    return this.read(actor, async (tx, area) => {
      const { workspaceId, student, teacher, role } = area;
      const now = new Date();

      const rows = await tx.lesson.findMany({
        where: { student, startsAt: { gte: from, lt: until } },
        orderBy: { startsAt: 'asc' },
        include: roster,
      });
      const pending = teacher
        ? await tx.lesson.findMany({
            where: { workspaceId, status: { in: ['planned', 'active'] }, endsAt: { lte: now } },
            orderBy: { startsAt: 'asc' },
            include: roster,
          })
        : [];
      const requests =
        role === 'guardian'
          ? []
          : await tx.lessonRequest.findMany({
              where: {
                student,
                ...(!teacher && { authorId: actor.userId }),
                status: { in: ['pending', 'proposed'] },
              },
              select: { id: true, startsAt: true, minutes: true, zone: true, status: true, ...roster },
              orderBy: { startsAt: 'asc' },
            });
      const hours = teacher
        ? await tx.availability.findUnique({ where: { workspaceId }, omit: { workspaceId: true } })
        : null;
      const studentCount = teacher ? await tx.student.count({ where: { workspaceId } }) : 0;
      const students =
        role === 'student'
          ? await tx.student.findMany({ where: student, select: { id: true, fullName: true, subject: true } })
          : [];
      return {
        items: rows.map((r) => summary(r, now)),
        pending: pending.map((r) => summary(r, now)),
        requests,
        hours,
        studentCount,
        students,
      };
    });
  }

  get(actor: Principal, id: string) {
    return this.read(actor, async (tx, area) => {
      const row = await tx.lesson.findFirst({
        where: { id, student: area.student },
        include: {
          ...roster,
          makeup: { select: { id: true } },
          notes: {
            where: area.visible,
            orderBy: { createdAt: 'asc' },
            select: { id: true, text: true, visibility: true },
          },
          revisions: { orderBy: { version: 'desc' }, take: 1 },
        },
      });
      if (!row) missing();
      const now = new Date();
      const result = row.revisions[0];
      // Only the dedicated attachment endpoint reads file contents.
      const attached = row.notes.length
        ? await tx.lessonNote.findMany({
            where: { lessonId: id, ...area.visible, attachment: { not: null } },
            select: { id: true },
          })
        : [];
      const files = new Set(attached.map((note) => note.id));
      const notes = row.notes.map((note) => ({ ...note, hasAttachment: files.has(note.id) }));
      const previous = area.teacher
        ? await tx.lessonNote.findMany({
            where: { lesson: { studentId: row.studentId, startsAt: { lt: row.startsAt } } },
            select: { text: true },
            orderBy: { createdAt: 'desc' },
            take: 3,
          })
        : [];
      const recent = area.teacher
        ? await tx.lesson.findMany({
            where: {
              workspaceId: area.workspaceId,
              studentId: row.studentId,
              startsAt: { lt: row.startsAt },
              status: 'completed',
            },
            orderBy: { startsAt: 'desc' },
            take: 10,
            select: {
              startsAt: true,
              revisions: { orderBy: { version: 'desc' }, take: 1, select: { topic: true, attended: true } },
            },
          })
        : [];
      return {
        ...summary(row, now),
        notes,
        previous,
        ...(result && { topic: result.topic, attended: result.attended }),
        ...(area.teacher && {
          topics: recent.flatMap(({ startsAt, revisions: [revision] }) =>
            revision?.attended && revision.topic ? [{ startsAt, topic: revision.topic }] : [],
          ),
          version: row.version,
          series: !!row.seriesId,
          hasMakeup: !!row.makeup,
          running: !!row.runningSince,
          seconds: Math.floor(elapsed(row, now) / 1000),
          pricing: row.pricing,
          rate: row.rate,
          ...(result && {
            amount: Number(result.amount),
            credits: result.credits,
            billable: result.billable,
            evaluation: result.evaluation,
            goal: result.goal,
          }),
        }),
      };
    });
  }

  attachment(actor: Principal, id: string, noteId: string) {
    return this.read(actor, async (tx, area) => {
      const row = await tx.lessonNote.findFirst({
        where: { id: noteId, lessonId: id, lesson: { student: area.student }, ...area.visible },
        select: { attachment: true },
      });
      if (!row?.attachment) missing();
      return row;
    });
  }

  // Recheck authorization before replay. Keep the receipt and notification intent atomic.
  private write(
    actor: Principal,
    event: string,
    input: { key: string },
    fn: (tx: Tx, area: Area) => Promise<{ id: string }>,
    roles: Role[] = ['teacher'],
  ) {
    return this.db.$transaction(
      async (tx) => {
        const area = await access(tx, actor, roles, true);
        const identity = { workspaceId: area.workspaceId, userId: actor.userId, key: input.key };
        const fingerprint = digest(JSON.stringify([area.role, event, input]));
        const receipt = await tx.lessonCommand.findUnique({ where: { workspaceId_userId_key: identity } });
        if (receipt) {
          if (receipt.fingerprint !== fingerprint) conflict('REQUEST_CONFLICT');
          if (!area.teacher) {
            const where = { id: receipt.resultId, student: area.student };
            if (!(await tx.lessonRequest.findFirst({ where })) && !(await tx.lesson.findFirst({ where })))
              missing();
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

  plan(actor: Principal, input: c.Plan) {
    return this.write(actor, 'plan', input, (tx, area) => planLessons(tx, area, input));
  }

  hours(actor: Principal, input: z.infer<typeof c.availability>) {
    return this.write(actor, 'hours', input, async (tx, { workspaceId }) => {
      const { key, ...data } = input;
      await tx.availability.upsert({
        where: { workspaceId },
        create: { workspaceId, ...data },
        update: data,
      });
      return { id: workspaceId };
    });
  }

  request(actor: Principal, input: z.infer<typeof c.request>) {
    return this.write(
      actor,
      'request',
      input,
      async (tx, area) => {
        const { key, ...data } = input;
        if (!(await tx.student.findFirst({ where: { ...area.student, id: data.studentId } }))) missing();
        return tx.lessonRequest.create({
          data: { ...data, workspaceId: area.workspaceId, authorId: actor.userId },
          select: { id: true },
        });
      },
      ['student'],
    );
  }

  answer(actor: Principal, id: string, input: z.infer<typeof c.answer>) {
    return this.write(
      actor,
      input.action + '/' + id,
      input,
      (tx, area) => respond(tx, area, actor.userId, id, input),
      input.action === 'propose' ? ['teacher'] : ['student', 'teacher'],
    );
  }

  mutate(
    actor: Principal,
    id: string,
    input: c.Result | z.infer<typeof c.transition> | z.infer<typeof c.note>,
  ) {
    const event =
      'action' in input
        ? input.action
        : 'text' in input
          ? 'note'
          : 'reason' in input
            ? 'correct'
            : 'complete';
    return this.write(actor, event + '/' + id, input, async (tx, area) => {
      const row = await tx.lesson.findFirst({ where: { id, workspaceId: area.workspaceId } });
      if (!row) missing();
      if ('version' in input && input.version !== row.version) conflict();
      if ('action' in input) return changeLesson(tx, row, input);
      if ('text' in input) {
        const { key, ...data } = input;
        await tx.lessonNote.create({ data: { ...data, lessonId: id } });
        return { id };
      }
      return finish(tx, row, input);
    });
  }
}
