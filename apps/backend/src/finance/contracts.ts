import { z } from 'zod';
import { title } from '../classroom/contracts';
import { id, price, priceRule, validPrice } from '../lessons/contracts';

const note = z.string().trim().max(500).describe('Visible only to the teacher.');
// A first limit for any time zone. The service checks the day of the teaching area.
const day = z.iso
  .date()
  .refine((v) => /^20\d\d-/.test(v) && Date.parse(v) <= Date.now() + 14 * 3600000)
  .describe('Must not be in the future.');
const base = {
  key: id,
  studentId: id,
  day,
  note,
  amount: z.int().min(1).max(100000000).describe('In kuruş.'),
};
export const paymentMethod = z.enum(['cash', 'transfer', 'card', 'other']);
export const entry = z.discriminatedUnion('kind', [
  z
    .strictObject({ ...base, kind: z.literal('package'), credits: z.int().min(1).max(200) })
    .describe('The full price becomes a debt and the lessons are credited at once.'),
  z.strictObject({ ...base, kind: z.literal('period'), title }),
  z.strictObject({ ...base, kind: z.literal('payment'), method: paymentMethod }),
]);
export const cancellation = z.strictObject({ key: id, reason: z.string().trim().min(1).max(300) });
export const studentPrice = z.strictObject({ key: id, ...price }).refine(validPrice).describe(priceRule);
