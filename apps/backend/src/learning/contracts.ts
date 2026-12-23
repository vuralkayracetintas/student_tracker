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

const minutes = z.int().min(1).max(180);
const recipientId = id.optional();
export const focusPlan = z.strictObject({
  key: id,
  studentId: id,
  minutes,
  breakMinutes: z.int().min(1).max(60),
  goal: z.int().min(5).max(720).describe('Daily target in minutes.'),
});
export const focusStart = z.strictObject({ key: id, studentId: id, recipientId, minutes });
export const focusChange = z
  .strictObject({ key: id, action: z.enum(['pause', 'resume', 'finish']) })
  .describe('The server measures the time. Finishing before one minute discards the session.');
export const mistake = z.strictObject({
  key: id,
  studentId: id,
  recipientId,
  title,
  text,
  image: picture.optional(),
});
export const mistakeChange = z.discriminatedUnion('action', [
  z.strictObject({ key: id, action: z.literal('mark'), solved: z.boolean() }),
  z.strictObject({ key: id, action: z.literal('remove') }),
]);
const count = z.int().min(0).max(1000);
export const examResult = z.strictObject({
  title,
  day: planItem.shape.day,
  correct: count,
  wrong: count,
  blank: count,
  penalty: z
    .union([z.literal(0), z.literal(3), z.literal(4)])
    .describe('Wrong answers that cancel one correct answer. 0 means no penalty.'),
});
export const exam = examResult
  .extend({ key: id, studentId: id })
  .refine((v) => v.correct + v.wrong + v.blank > 0);
export const examRemoval = z.strictObject({ key: id, action: z.literal('remove') });
