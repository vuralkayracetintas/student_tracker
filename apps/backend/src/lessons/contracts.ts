import { lessonWork, groupTarget } from '../classroom/contracts';
import { z } from 'zod';

export const id = z.uuid();
const key = id;
const version = z.int().nonnegative();
const zone = z
  .string()
  .max(64)
  .refine((value) => {
    try {
      new Intl.DateTimeFormat('tr', { timeZone: value });
      return true;
    } catch {
      return false;
    }
  });
const text = z.string().trim().max(1000);
const startsAt = z.iso.datetime().refine((v) => /^20\d\d-/.test(v));
const minutes = z.int().min(1).max(720);
const time = { startsAt, minutes, zone };
const slot = { ...time, location: text, online: z.boolean() };
const scope = z.enum(['one', 'following', 'series']);
export const price = {
  pricing: z.enum(['free', 'package', 'hourly', 'fixed']),
  rate: z.int().min(0).max(100000000),
};
export function validPrice(v: { pricing: string; rate: number }) {
  return (v.pricing === 'fixed' || v.pricing === 'hourly') === v.rate > 0;
}
export const priceRule =
  'rate must be positive for "hourly" or "fixed" pricing and 0 for "free" or "package".';
const individual = z.strictObject({
  key,
  studentId: id,
  ...slot,
  count: z.int().min(1).max(52),
  intervalWeeks: z.int().min(1).max(4),
  ...price,
});
export const plan = z
  .union([individual, individual.omit({ studentId: true }).extend(groupTarget)])
  .refine(validPrice)
  .describe(priceRule);
export const availability = z
  .strictObject({
    key,
    zone,
    weekdays: z.array(z.int().min(1).max(7)).min(1).max(7),
    gap: z.int().min(0).max(240),
    holidays: z.array(z.iso.date()).max(366),
    start: z.int().min(0).max(1439),
    end: z.int().min(1).max(1440),
  })
  .refine((v) => v.start < v.end)
  .describe('start must be earlier than end, in minutes after local midnight.');
export const request = z.strictObject({ key, studentId: id, ...time });
export const answer = z.discriminatedUnion('action', [
  z.strictObject({ key, action: z.literal('propose'), ...time }),
  z.strictObject({ key, action: z.enum(['accept', 'reject']) }),
]);
const change = { key, version };
const visibility = z.enum(['private', 'student', 'guardian', 'both']);
export const transition = z.discriminatedUnion('action', [
  z.strictObject({ ...change, action: z.literal('undoStart'), confirmed: z.literal(true) }),
  z.strictObject({ ...change, action: z.literal('noteVisibility'), noteId: id, visibility }),
  z.strictObject({ ...change, action: z.literal('price'), ...price }).refine(validPrice).describe(priceRule),
  z.strictObject({ ...change, action: z.enum(['start', 'pause', 'resume']) }),
  z.strictObject({ ...change, action: z.enum(['cancel', 'postpone']), scope }),
  z.strictObject({ ...change, action: z.literal('makeup'), ...slot }),
  z.strictObject({ ...change, action: z.literal('reschedule'), ...slot, scope }),
]);
export const note = z.strictObject({
  key,
  text: text.min(1),
  visibility: visibility.default('private'),
  attachment: z.string().max(80000).min(4).pipe(z.base64()).optional(),
});
const result = {
  ...change,
  attended: z.boolean(),
  chargeAbsent: z.boolean().default(false),
  topic: text,
  evaluation: text,
  goal: text,
};
export const maxSeconds = 86400;
const seconds = z.int().min(0).max(maxSeconds);
export const complete = z.strictObject({
  ...result,
  homework: lessonWork.optional(),
  seconds: seconds.optional(),
});
export const correct = z.strictObject({ ...result, reason: text.min(1), seconds });
export const attendance = z.strictObject({
  key,
  topic: text,
  homework: lessonWork.extend({ lessonIds: z.array(id).min(1).max(100) }).optional(),
  seconds: seconds.optional(),
  participants: z
    .array(
      z.strictObject({
        id,
        version,
        attended: z.boolean(),
        chargeAbsent: z.boolean().default(false),
        evaluation: text,
        goal: text,
      }),
    )
    .min(1)
    .max(100),
});
export const range = z.strictObject({ from: startsAt, until: startsAt.optional() }).refine((v) => {
  if (!v.until) return true;
  const hours = (Date.parse(v.until) - Date.parse(v.from)) / 3600000;
  return hours >= 166 && hours <= 170;
});
export type Plan = z.infer<typeof plan>;
export type Slot = Pick<Plan, 'startsAt' | 'zone' | 'minutes' | 'location' | 'online'>;
export type Result = z.infer<typeof complete> | z.infer<typeof correct>;
export const writeResult = z.strictObject({ id });
