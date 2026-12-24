import { z } from 'zod';
import { price } from '../lessons/contracts';
import { operation } from '../lessons/openapi';
import * as c from './contracts';

const id = z.uuid(),
  str = z.string(),
  int = z.int();
const student = z.strictObject({ id, fullName: str, subject: str });
const sums = {
  credits: int.describe('Lessons left in packages.'),
  balance: int.describe('In kuruş. Negative when paid in advance.'),
  overdue: int.describe('Unpaid part of debts that are at least 7 days old, in kuruş.'),
  due: z.iso.date().nullable().describe('When the oldest unpaid debt becomes overdue.'),
};
const line = z.strictObject({
  id,
  kind: z.enum(['lesson', 'package', 'period', 'payment']),
  day: z.iso.date(),
  title: str,
  amount: int,
  credits: int,
  left: int.nullable().describe('Lessons left right after this package movement was recorded.'),
  // Returned only to the teacher.
  note: str.optional(),
  method: c.paymentMethod.nullable().optional(),
  voided: z.boolean().optional(),
  reason: str.optional(),
});
export const statement = z.strictObject({
  today: z.iso.date(),
  student,
  ...sums,
  price: z.strictObject(price).optional(),
  lines: z.array(line),
});
export const overview = z.strictObject({
  today: z.iso.date(),
  students: z.array(student.extend(sums)),
  months: z.array(
    z.strictObject({
      month: str,
      charged: int,
      collected: int,
      weeks: z.array(int).length(5).describe('Collected on days 1-7, 8-14, 15-21, 22-28 and 29-31.'),
    }),
  ),
});

export const financePaths = {
  '/finance': { get: operation('finance', [], undefined, overview) },
  '/finance/students/{id}': { get: operation('statement', ['id'], undefined, statement) },
  '/finance/students/{id}/price': { post: operation('setStudentPrice', ['id'], c.studentPrice) },
  '/finance/entries': { post: operation('addLedgerEntry', [], c.entry) },
  '/finance/entries/{id}/void': { post: operation('voidLedgerEntry', ['id'], c.cancellation) },
};
