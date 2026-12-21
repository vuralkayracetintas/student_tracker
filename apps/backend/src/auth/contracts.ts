import { BadRequestException } from '@nestjs/common';
import { z } from 'zod';

export const email = z.string().trim().max(254).toLowerCase().pipe(z.email());
const password = z.string().min(12).max(128);
export const code = z.string().regex(/^[0-9a-f]{32}$/);
export const role = z.enum(['teacher', 'student', 'guardian']);
export const credentials = z.strictObject({ email, password });
export const recovery = z.strictObject({ email });
export const verification = z.strictObject({ code, password });
export const replacement = z.strictObject({ code, password });
export const workspace = z.strictObject({ name: z.string().trim().min(1).max(80) });
export const selection = z.strictObject({ membershipId: z.uuid(), role });

export function parse<T extends z.ZodType>(schema: T, body: unknown): z.output<T> {
  const result = schema.safeParse(body);
  if (!result.success) throw new BadRequestException({ code: 'INVALID_INPUT' });
  return result.data;
}
