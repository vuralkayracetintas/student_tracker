import { Injectable } from '@nestjs/common';
import { Prisma, Role } from '@prisma/client';
import { z } from 'zod';
import { Database } from '../auth/database';
import { Principal } from '../auth/session';
import { advance, history, isLate, pictured } from '../classroom/work';
import { access, Area, missing, Tx } from '../lessons/access';
import { writeCommand } from '../lessons/command';
import * as c from './contracts';

const learners: Role[] = ['student', 'guardian'];
const identity = { id: true, fullName: true, subject: true } as const;

// Everything here belongs to one linked student. Fees, private notes, the
// teacher's evaluation and goal, and group members are never selected.
@Injectable()
export class LearningService {
  constructor(private readonly db: Database) {}

  private read<T>(actor: Principal, roles: Role[], fn: (tx: Tx, area: Area) => Promise<T>) {
    return this.db.$transaction(async (tx) => fn(tx, await access(tx, actor, roles)), {
      isolationLevel: Prisma.TransactionIsolationLevel.RepeatableRead,
    });
  }

  learners(actor: Principal) {
    return this.read(actor, learners, async (tx, { student }) => ({
      students: await tx.student.findMany({
        where: student,
        select: identity,
        orderBy: [{ fullName: 'asc' }, { id: 'asc' }],
      }),
    }));
  }

  view(actor: Principal, studentId: string) {
    return this.read(actor, learners, async (tx, area) => {
      const student = await tx.student.findFirst({
        where: { ...area.student, id: studentId },
        select: identity,
      });
      if (!student) missing();
      const own = area.role === 'student';
      const where = { workspaceId: area.workspaceId, studentId };
      const lessons = await tx.lesson.findMany({
        where,
        orderBy: [{ startsAt: 'asc' }, { id: 'asc' }],
        select: {
          id: true,
          groupSubject: true,
          startsAt: true,
          endsAt: true,
          online: true,
          location: true,
          status: true,
          notes: { where: area.visible, orderBy: { createdAt: 'asc' }, select: { id: true, text: true } },
          revisions: {
            orderBy: { version: 'desc' },
            take: 1,
            select: { attended: true, topic: true },
          },
        },
      });
      const homework = await tx.recipient.findMany({
        where,
        orderBy: [{ assignment: { dueAt: 'asc' } }, { id: 'asc' }],
        select: {
          id: true,
          version: true,
          status: true,
          submittedAt: true,
          history,
          assignment: {
            select: {
              title: true,
              text: true,
              type: true,
              dueAt: true,
              material: { select: { id: true, title: true, text: true, url: true } },
            },
          },
        },
      });
      const materialIds = homework.flatMap((row) => row.assignment.material?.id ?? []);
      const images = await tx.material.findMany({
        where: { workspaceId: area.workspaceId, id: { in: materialIds }, image: { not: null } },
        select: { id: true },
      });
      const withImage = new Set(images.map((m) => m.id));
      const handedImage = own ? await pictured(tx, where) : () => false;
      const now = new Date();
      return {
        student,
        lessons: lessons.map(({ groupSubject, revisions: [result], status, ...row }) => ({
          ...row,
          status,
          subject: groupSubject ?? student.subject,
          pending: row.endsAt <= now && (status === 'planned' || status === 'active'),
          ...(status === 'completed' && result && { attended: result.attended, topic: result.topic }),
        })),
        homework: homework.map(({ assignment: { material, ...work }, ...row }) => ({
          ...work,
          ...row,
          late: isLate(row, work.dueAt, now),
          resource: material && {
            title: material.title,
            text: material.text,
            url: material.url,
            hasImage: withImage.has(material.id),
          },
          // The hand-in itself stays between the student and the teacher.
          history: row.history.map((entry) => ({
            ...entry,
            text: own ? entry.text : '',
            hasImage: handedImage(row.id, entry.version),
          })),
        })),
        ...(own && {
          requests: await tx.lessonRequest.findMany({
            where: { ...where, authorId: actor.userId, status: { in: ['pending', 'proposed'] } },
            select: { id: true, startsAt: true, minutes: true, status: true },
            orderBy: { startsAt: 'asc' },
          }),
          plan: (
            await tx.studyItem.findMany({
              where: { ...where, userId: actor.userId },
              select: { id: true, title: true, day: true, done: true, recipientId: true },
              orderBy: [{ day: 'asc' }, { id: 'asc' }],
            })
          ).map((item) => ({ ...item, day: item.day.toISOString().slice(0, 10) })),
        }),
      };
    });
  }

  // Attaching a resource to homework shares that resource with its recipients.
  resourceImage(actor: Principal, id: string) {
    return this.read(actor, learners, async (tx, area) => {
      const row = await tx.recipient.findFirst({
        where: { id, student: area.student },
        select: { assignment: { select: { material: { select: { image: true } } } } },
      });
      const image = row?.assignment.material?.image;
      if (!image) missing();
      return { image };
    });
  }

  handInImage(actor: Principal, recipientId: string, version: number) {
    return this.read(actor, ['student'], async (tx, area) => {
      const row = await tx.workEntry.findFirst({
        where: { recipientId, version, recipient: { student: area.student } },
        select: { image: true },
      });
      if (!row?.image) missing();
      return { image: row.image };
    });
  }

  handIn(actor: Principal, id: string, input: z.infer<typeof c.handIn>) {
    return writeCommand(
      this.db,
      actor,
      'handIn/' + id,
      input,
      async (tx, area) => {
        const row = await tx.recipient.findFirst({ where: { id, student: area.student } });
        if (!row) missing();
        const { version, text, image } = input;
        return advance(tx, row, version, 'submitted', { feedback: '', fromStudent: true, text, image });
      },
      ['student'],
    );
  }

  addPlan(actor: Principal, input: z.infer<typeof c.planItem>) {
    return writeCommand(
      this.db,
      actor,
      'studyItem',
      input,
      async (tx, area) => {
        const { studentId, recipientId, title, day } = input;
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
        return tx.studyItem.create({
          data: {
            workspaceId: area.workspaceId,
            userId: actor.userId,
            studentId,
            recipientId,
            title,
            day: new Date(day),
          },
          select: { id: true },
        });
      },
      ['student'],
    );
  }

  changePlan(actor: Principal, id: string, input: z.infer<typeof c.planChange>) {
    return writeCommand(
      this.db,
      actor,
      'studyItem/' + id,
      input,
      async (tx, area) => {
        const row = await tx.studyItem.findFirst({
          where: { id, userId: actor.userId, student: area.student },
          select: { id: true, studentId: true },
        });
        if (!row) missing();
        if (input.action === 'remove') {
          await tx.studyItem.delete({ where: { id } });
          return { id: row.studentId };
        }
        await tx.studyItem.update({ where: { id }, data: { done: input.done } });
        return { id };
      },
      ['student'],
    );
  }
}
