import { z } from 'zod';
import { picture, text, title } from '../classroom/contracts';
import { id } from '../lessons/contracts';

export const handIn = z
  .strictObject({ key: id, version: z.int().nonnegative(), text, image: picture.optional() })
  .describe('The note may be empty. Each attempt is stored separately.');
export const planItem = z.strictObject({
  key: id,
  studentId: id,
  title,
  day: z.iso.date().refine((v) => /^20\d\d-/.test(v)),
  recipientId: id.optional(),
});
export const planChange = z.discriminatedUnion('action', [
  z.strictObject({ key: id, action: z.literal('mark'), done: z.boolean() }),
  z.strictObject({ key: id, action: z.literal('remove') }),
]);
