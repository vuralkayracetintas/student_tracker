import { Injectable } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { Database } from '../auth/database';
import { Principal } from '../auth/session';
import { access } from '../lessons/access';

const day = 86400000;
const pastDays = 7;
const plannedDays = 60;
const maxLessons = 500;
const maxTasks = 20;
const roster = { select: { fullName: true, subject: true } } as const;

/**
 * What the phone may copy to its calendar and home screen. Places, links, notes
 * and prices are never part of it, so they cannot leave the app this way.
 */
@Injectable()
export class AgendaService {
  constructor(private readonly db: Database) {}

  read(actor: Principal) {
    const now = new Date();
    return this.db.$transaction(
      async (tx) => {
        const { workspaceId, teacher, student } = await access(tx, actor, ['teacher', 'student', 'guardian']);
        const lessons = await tx.lesson.findMany({
          where: {
            student,
            ...(teacher && { primaryRow: true }),
            status: { in: ['planned', 'active', 'completed'] },
            startsAt: { gte: new Date(+now - pastDays * day), lt: new Date(+now + plannedDays * day) },
          },
          select: {
            id: true,
            startsAt: true,
            endsAt: true,
            status: true,
            groupName: true,
            groupSubject: true,
            student: roster,
          },
          orderBy: [{ startsAt: 'asc' }, { id: 'asc' }],
          take: maxLessons,
        });
        // The teacher checks what was handed in, the others see what is still open.
        const tasks = await tx.recipient.findMany({
          where: {
            workspaceId,
            student,
            status: { in: teacher ? ['submitted'] : ['assigned', 'revise'] },
          },
          select: { id: true, student: roster, assignment: { select: { title: true, dueAt: true } } },
          orderBy: [{ assignment: { dueAt: 'asc' } }, { id: 'asc' }],
          take: maxTasks,
        });
        return {
          lessons: lessons.map((l) => ({
            id: l.id,
            startsAt: l.startsAt,
            endsAt: l.endsAt,
            done: l.status === 'completed',
            title: l.groupSubject ?? l.student.subject,
            person: (teacher && l.groupName) || l.student.fullName,
          })),
          tasks: tasks.map((t) => ({
            title: t.assignment.title,
            dueAt: t.assignment.dueAt,
            person: t.student.fullName,
          })),
        };
      },
      { isolationLevel: Prisma.TransactionIsolationLevel.RepeatableRead },
    );
  }
}
