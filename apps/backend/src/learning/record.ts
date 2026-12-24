import { Prisma } from '@prisma/client';
import { history, isLate, pictured } from '../classroom/work';
import { Area, Tx } from '../lessons/access';

export const identity = { id: true, fullName: true, subject: true } as const;
type Identity = Prisma.StudentGetPayload<{ select: typeof identity }>;

/**
 * Lessons and homework of one student, limited to what the given role may read.
 * Fees, other notes, the teacher's evaluation and goal, and group members are
 * never selected. The caller has already checked access to the student.
 */
export async function readRecord(
  tx: Tx,
  area: Pick<Area, 'workspaceId' | 'role' | 'visible'>,
  student: Identity,
  now: Date,
) {
  const { visible } = area;
  const own = area.role === 'student';
  const where = { workspaceId: area.workspaceId, studentId: student.id };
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
      notes: { where: visible, orderBy: { createdAt: 'asc' }, select: { id: true, text: true } },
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
  };
}
