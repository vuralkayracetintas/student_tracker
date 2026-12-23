import { z } from 'zod';
import { entry } from '../classroom/openapi';
import { operation } from '../lessons/openapi';
import * as c from './contracts';

const id = z.uuid(),
  str = z.string(),
  bool = z.boolean();
const student = z.strictObject({ id, fullName: str, subject: str });
const image = z.strictObject({ image: str });
export const view = z.strictObject({
  student,
  lessons: z.array(
    z.strictObject({
      id,
      subject: str,
      startsAt: str,
      endsAt: str,
      online: bool,
      location: str,
      status: z.enum(['planned', 'active', 'completed', 'postponed', 'cancelled']),
      pending: bool,
      notes: z.array(z.strictObject({ id, text: str })),
      attended: bool.optional(),
      topic: str.optional(),
    }),
  ),
  homework: z.array(
    z.strictObject({
      id,
      version: z.int(),
      status: entry.shape.status,
      submittedAt: str.nullable(),
      late: bool,
      title: str,
      text: str,
      type: str,
      dueAt: str,
      resource: z.strictObject({ title: str, text: str, url: str, hasImage: bool }).nullable(),
      history: z.array(entry),
    }),
  ),
  // Returned only to the student.
  requests: z
    .array(
      z.strictObject({ id, startsAt: str, minutes: z.int(), status: z.enum(['pending', 'proposed']) }),
    )
    .optional(),
  plan: z
    .array(z.strictObject({ id, title: str, day: z.iso.date(), done: bool, recipientId: id.nullable() }))
    .optional(),
});

export const learningPaths = {
  '/learning': { get: operation('learners', [], undefined, z.strictObject({ students: z.array(student) })) },
  '/learning/students/{id}': { get: operation('learnerView', ['id'], undefined, view) },
  '/learning/homework/{id}': { post: operation('handInWork', ['id'], c.handIn) },
  '/learning/homework/{id}/resource': { get: operation('homeworkResource', ['id'], undefined, image) },
  '/learning/homework/{id}/image/{version}': {
    get: operation('ownHandInImage', ['id', 'version'], undefined, image),
  },
  '/learning/plan': { post: operation('addStudyItem', [], c.planItem) },
  '/learning/plan/{id}': { post: operation('changeStudyItem', ['id'], c.planChange) },
};
