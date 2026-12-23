import { z } from 'zod';
import { operation } from '../lessons/openapi';
import * as c from './contracts';

const id = z.uuid(),
  str = z.string(),
  version = z.int(),
  status = z.enum(['assigned', 'submitted', 'revise', 'completed']);
const count = z.int().nullable();
export const entry = z.strictObject({
  version,
  status,
  feedback: str,
  correct: count,
  wrong: count,
  blank: count,
  fromStudent: z.boolean(),
  text: str,
  hasImage: z.boolean(),
  createdAt: str,
});
const recipient = z.strictObject({
  id,
  studentId: id,
  version,
  status,
  submittedAt: str.nullable(),
  late: z.boolean(),
  history: z.array(entry),
});
const content = { id, title: str, text: str, type: str };
const overview = z.strictObject({
  students: z.array(z.strictObject({ id, fullName: str, subject: str })),
  groups: z.array(
    z.strictObject({
      id,
      name: str,
      subject: str,
      version,
      members: z.array(z.strictObject({ studentId: id })),
    }),
  ),
  materials: z.array(
    z.strictObject({ ...content, studentId: id.nullable(), kind: str, url: str, hasImage: z.boolean() }),
  ),
  assignments: z.array(
    z.strictObject({
      ...content,
      materialId: id.nullable(),
      dueAt: str,
      groupName: str.nullable(),
      recipients: z.array(recipient),
    }),
  ),
});

export const classroomPaths = {
  '/classroom': { get: operation('classroom', [], undefined, overview) },
  '/classroom/groups': { post: operation('createGroup', [], c.group) },
  '/classroom/groups/{id}': { post: operation('editGroup', ['id'], c.editGroup) },
  '/classroom/materials': { post: operation('createMaterial', [], c.material) },
  '/classroom/materials/{id}/image': {
    get: operation('materialImage', ['id'], undefined, z.strictObject({ image: str })),
  },
  '/classroom/recipients/{id}/image/{version}': {
    get: operation('handInImage', ['id', 'version'], undefined, z.strictObject({ image: str })),
  },
  '/classroom/assignments': { post: operation('assignWork', [], c.assignment) },
  '/classroom/recipients/{id}': { post: operation('reviewWork', ['id'], c.review) },
};
