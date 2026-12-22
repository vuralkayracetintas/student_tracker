import { randomBytes } from 'node:crypto';
import { z } from 'zod';

// 16 independent base32 characters, without I/O/0/1. Separators are display-only.
const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
export const invitationCode = z.string().regex(/^[A-HJ-NP-Z2-9]{16}$/);
export const redeem = z.strictObject({ code: invitationCode });
export const inviteRole = z.enum(['student', 'guardian']);

export function newCode() {
  return Array.from(randomBytes(16), byte => alphabet[byte & 31]).join('');
}
