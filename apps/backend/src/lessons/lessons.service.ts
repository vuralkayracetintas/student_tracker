import { writeCommand } from './command';
import { Injectable } from '@nestjs/common';
import { Lesson, Prisma, Role } from '@prisma/client';
import { z } from 'zod';
import { Database } from '../auth/database';
import { Principal } from '../auth/session';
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
    ...(row.groupSubject && { subject: row.groupSubject }),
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
        where: { student, ...(teacher && { primaryRow: true }), startsAt: { gte: from, lt: until } },
        orderBy: { startsAt: 'asc' },
        include: roster,
      });
      const pending = teacher
        ? await tx.lesson.findMany({
            where: {
              workspaceId,
              primaryRow: true,
              status: { in: ['planned', 'active'] },
              endsAt: { lte: now },
            },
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
      const calendarItem = (r: (typeof rows)[number]) => ({
        ...summary(r, now),
        ...(teacher && r.groupName && { fullName: r.groupName }),
      });
      return {
        ...(teacher && {
          groups: await tx.studyGroup.findMany({
            where: { workspaceId },
            select: { id: true, name: true, version: true, subject: true },
            orderBy: { name: 'asc' },
          }),
        }),
        items: rows.map(calendarItem),
        pending: pending.map(calendarItem),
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
          summary: { select: { evaluation: true, practice: true, visibility: true } },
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
      const { summary: written } = row;
      const shared =
        !area.teacher && written && (written.visibility === area.role || written.visibility === 'both');
      const participants =
        area.teacher && row.meetingId
          ? await tx.lesson.findMany({
              where: { workspaceId: area.workspaceId, meetingId: row.meetingId },
              select: {
                id: true,
                version: true,
                pricing: true,
                student: { select: { fullName: true } },
                revisions: { orderBy: { version: 'desc' }, take: 1, select: { attended: true } },
              },
              orderBy: { studentId: 'asc' },
            })
          : [];
      const checks = area.teacher
        ? await tx.recipient.findMany({
            where: {
              workspaceId: area.workspaceId,
              studentId: row.studentId,
              OR: [{ status: 'submitted' }, { lessonId: id }],
            },
            select: { lessonId: true, status: true, assignment: { select: { title: true } } },
          })
        : [];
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
        ...(shared && { summary: { evaluation: written.evaluation, practice: written.practice } }),
        ...(area.teacher && {
          homework: checks.filter((r) => r.lessonId === id).map((r) => r.assignment.title),
          checks: checks.filter((r) => r.status === 'submitted').map((r) => r.assignment.title),
          ...(row.meetingId && {
            groupName: row.groupName,
            participants: participants.map((p) => ({
              id: p.id,
              version: p.version,
              pricing: p.pricing,
              fullName: p.student.fullName,
              attended: p.revisions[0]?.attended,
            })),
          }),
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

  plan(actor: Principal, input: c.Plan) {
    return writeCommand(this.db, actor, 'plan', input, (tx, area) => planLessons(tx, area, input));
  }

  hours(actor: Principal, input: z.infer<typeof c.availability>) {
    return writeCommand(this.db, actor, 'hours', input, async (tx, { workspaceId }) => {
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
    return writeCommand(
      this.db,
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
    return writeCommand(
      this.db,
      actor,
      input.action + '/' + id,
      input,
      (tx, area) => respond(tx, area, actor.userId, id, input),
      input.action === 'propose' ? ['teacher'] : ['student', 'teacher'],
    );
  }

  attendance(actor: Principal, id: string, input: z.infer<typeof c.attendance>) {
    return writeCommand(this.db, actor, 'attendance/' + id, input, async (tx, { workspaceId }) => {
      const anchor = await tx.lesson.findFirst({ where: { id, workspaceId } });
      if (!anchor?.meetingId) missing();
      const rows = await tx.lesson.findMany({
        where: { workspaceId, meetingId: anchor.meetingId },
        orderBy: { studentId: 'asc' },
      });
      const entries = new Map(input.participants.map((p) => [p.id, p]));
      if (rows.length !== entries.size || entries.size !== input.participants.length) conflict();
      // A stale or repeated roll call is a conflict, even if the first one used the last credit.
      if (rows.some((row) => entries.get(row.id)?.version !== row.version)) conflict();
      const packageStudentIds = rows
        .filter((row) => {
          const entry = entries.get(row.id);
          return row.pricing === 'package' && entry && (entry.attended || entry.chargeAbsent);
        })
        .map((row) => row.studentId);
      if (packageStudentIds.length) {
        const balances = await tx.student.findMany({
          where: { workspaceId, id: { in: packageStudentIds } },
          select: { id: true, packageCredits: true },
        });
        const credits = new Map(balances.map((b) => [b.id, b.packageCredits]));
        const emptyLessonIds = rows
          .filter((row) => {
            const entry = entries.get(row.id);
            return (
              row.pricing === 'package' &&
              entry &&
              (entry.attended || entry.chargeAbsent) &&
              (credits.get(row.studentId) ?? 0) < 1
            );
          })
          .map((row) => row.id);
        if (emptyLessonIds.length) conflict('PACKAGE_EMPTY', { lessonIds: emptyLessonIds });
      }
      const now = new Date();
      for (const row of rows) {
        const entry = entries.get(row.id)!;
        await finish(tx, row, { ...entry, key: input.key, topic: input.topic, seconds: input.seconds }, now);
      }
      if (input.homework) {
        const { lessonIds, ...work } = input.homework;
        const chosen = rows.filter((row) => lessonIds.includes(row.id));
        if (chosen.length !== lessonIds.length) conflict();
        await tx.assignment.create({
          data: {
            ...work,
            workspaceId,
            groupName: anchor.groupName,
            recipients: {
              createMany: { data: chosen.map((row) => ({ studentId: row.studentId, lessonId: row.id })) },
            },
          },
        });
      }
      return { id };
    });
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
    return writeCommand(this.db, actor, event + '/' + id, input, async (tx, area) => {
      const row = await tx.lesson.findFirst({ where: { id, workspaceId: area.workspaceId } });
      if (!row) missing();
      if ('version' in input && input.version !== row.version) conflict();
      if ('action' in input) return changeLesson(tx, row, input);
      if ('text' in input) {
        const { key, ...data } = input;
        await tx.lessonNote.create({ data: { ...data, lessonId: id } });
        return { id };
      }
      if (row.meetingId && !('reason' in input)) conflict();
      const result = await finish(tx, row, input);
      if ('homework' in input && input.homework) {
        await tx.assignment.create({
          data: {
            ...input.homework,
            workspaceId: row.workspaceId,
            recipients: { createMany: { data: [{ studentId: row.studentId, lessonId: id }] } },
          },
        });
      }
      return result;
    });
  }
}
