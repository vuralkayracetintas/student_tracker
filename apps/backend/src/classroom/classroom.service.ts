import { Injectable } from '@nestjs/common';
import { z } from 'zod';
import { Database } from '../auth/database';
import { Principal } from '../auth/session';
import { access, missing } from '../lessons/access';
import { writeCommand } from '../lessons/command';
import { conflict } from '../lessons/rules';
import { groupFields, resolveTarget } from './groups';
import * as c from './contracts';

@Injectable()
export class ClassroomService {
  constructor(private readonly db: Database) {}

  overview(actor: Principal) {
    return this.db.$transaction(
      async (tx) => {
        const { workspaceId } = await access(tx, actor, ['teacher']);
        const where = { workspaceId };
        const students = await tx.student.findMany({
          where,
          select: { id: true, fullName: true, subject: true },
          orderBy: { fullName: 'asc' },
        });
        const groups = await tx.studyGroup.findMany({ where, select: groupFields, orderBy: { name: 'asc' } });
        const materials = await tx.material.findMany({
          where,
          omit: { workspaceId: true, image: true, createdAt: true },
          orderBy: { createdAt: 'desc' },
        });
        const images = await tx.material.findMany({
          where: { ...where, image: { not: null } },
          select: { id: true },
        });
        const attached = new Set(images.map((m) => m.id));
        const assignments = await tx.assignment.findMany({
          where,
          orderBy: [{ dueAt: 'asc' }, { id: 'asc' }],
          omit: { workspaceId: true },
          include: {
            recipients: {
              orderBy: [{ studentId: 'asc' }, { id: 'asc' }],
              omit: { workspaceId: true, assignmentId: true, lessonId: true },
              include: {
                history: { orderBy: { version: 'desc' }, omit: { recipientId: true } },
              },
            },
          },
        });
        const now = new Date();
        return {
          students,
          groups,
          materials: materials.map((m) => ({ ...m, hasImage: attached.has(m.id) })),
          assignments: assignments.map((a) => ({
            ...a,
            recipients: a.recipients.map((r) => ({
              ...r,
              late: (r.status === 'revise' ? now : (r.submittedAt ?? now)) > a.dueAt,
            })),
          })),
        };
      },
      { isolationLevel: 'RepeatableRead' },
    );
  }

  image(actor: Principal, id: string) {
    return this.db.$transaction(
      async (tx) => {
        const { workspaceId } = await access(tx, actor, ['teacher']);
        const item = await tx.material.findFirst({ where: { workspaceId, id }, select: { image: true } });
        if (!item?.image) missing();
        return item;
      },
      { isolationLevel: 'RepeatableRead' },
    );
  }

  saveGroup(actor: Principal, input: z.infer<typeof c.group> | z.infer<typeof c.editGroup>, id?: string) {
    return writeCommand(this.db, actor, 'group/' + (id ?? 'new'), input, async (tx, { workspaceId }) => {
      const { students, name, subject } = input;
      if ((await tx.student.count({ where: { workspaceId, id: { in: students } } })) !== students.length)
        missing();
      const members = students.map((studentId) => ({ studentId }));
      if (!id)
        return tx.studyGroup.create({
          data: { workspaceId, name, subject, members: { createMany: { data: members } } },
          select: { id: true },
        });
      const current = await tx.studyGroup.findFirst({ where: { id, workspaceId } });
      if (!current) missing();
      if (!('version' in input) || current.version !== input.version) conflict();
      await tx.groupMember.deleteMany({ where: { workspaceId, groupId: id } });
      return tx.studyGroup.update({
        where: { id },
        data: { name, subject, version: { increment: 1 }, members: { createMany: { data: members } } },
        select: { id: true },
      });
    });
  }

  material(actor: Principal, input: z.infer<typeof c.material>) {
    return writeCommand(this.db, actor, 'material', input, async (tx, { workspaceId }) => {
      const { key, ...data } = input;
      if (data.studentId) await resolveTarget(tx, workspaceId, { studentId: data.studentId });
      return tx.material.create({ data: { ...data, workspaceId }, select: { id: true } });
    });
  }

  assign(actor: Principal, input: z.infer<typeof c.assignment>) {
    return writeCommand(this.db, actor, 'assign', input, async (tx, { workspaceId }) => {
      const { title, text, type, dueAt, materialId } = input;
      const { students, groupName } = await resolveTarget(tx, workspaceId, input);
      if (
        materialId &&
        !(await tx.material.findFirst({
          where: { workspaceId, id: materialId, studentId: null },
          select: { id: true },
        }))
      )
        missing();
      return tx.assignment.create({
        data: {
          workspaceId,
          title,
          text,
          type,
          dueAt,
          materialId,
          groupName,
          recipients: { createMany: { data: students.map((studentId) => ({ studentId })) } },
        },
        select: { id: true },
      });
    });
  }

  review(actor: Principal, id: string, input: z.infer<typeof c.review>) {
    return writeCommand(this.db, actor, 'review/' + id, input, async (tx, { workspaceId }) => {
      const row = await tx.recipient.findFirst({ where: { workspaceId, id } });
      if (!row) missing();
      const { status, version } = input;
      const submitting = status === 'submitted';
      if (
        row.version !== version ||
        (submitting
          ? !['assigned', 'revise'].includes(row.status)
          : !['submitted', 'completed'].includes(row.status))
      )
        conflict();
      const now = new Date();
      const entry =
        input.status === 'submitted'
          ? { feedback: '' }
          : { feedback: input.feedback, correct: input.correct, wrong: input.wrong, blank: input.blank };
      return tx.recipient.update({
        where: { id },
        data: {
          status,
          version: { increment: 1 },
          ...(submitting && { submittedAt: now }),
          history: { create: { ...entry, status, version: version + 1, createdAt: now } },
        },
        select: { id: true },
      });
    });
  }
}
