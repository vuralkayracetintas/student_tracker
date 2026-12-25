import { z } from 'zod';
import { credentials } from '../auth/contracts';

export const pageSize = 25;
export const giftLimit = 366;
const page = z.coerce.number().int().min(1).max(10_000).default(1);

export const login = credentials.extend({ code: z.string().regex(/^\d{6}$/) });
export const accountId = z.uuid();
export const accountQuery = z.strictObject({
  q: z.string().trim().toLowerCase().max(254).default(''),
  status: z.enum(['all', 'active', 'suspended', 'plus']).default('all'),
  page,
});
export const auditQuery = z.strictObject({ page });
export const reasoned = z.strictObject({ reason: z.string().trim().min(3).max(300) });
/** The gift lasts through this day in Türkiye. */
export const giftInput = reasoned.extend({ until: z.iso.date() });
export const endOfDay = (day: string) => new Date(day + 'T23:59:59.999+03:00');
