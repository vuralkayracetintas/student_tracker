import { z } from 'zod';
import { email } from '../auth/contracts';
import { invitationCode, inviteRole } from './code';

export const revocation = z.strictObject({ linked: z.boolean() });
export const issue = z.strictObject({ role: inviteRole, email });
const row = z.strictObject({
  id: z.uuid(), role: inviteRole, email: z.email(), expiresAt: z.iso.datetime(), linked: z.boolean(),
});
export const issued = z.strictObject({ invitation: row, code: invitationCode });
export const page = z.strictObject({ items: z.array(row) });
export const preview = z.strictObject({ workspace: z.string(), role: inviteRole });
