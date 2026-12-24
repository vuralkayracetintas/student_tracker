import { z } from 'zod';
import { id } from '../lessons/contracts';

const text = z.string().trim().max(1000);
const change = { key: id, version: z.int().nonnegative().describe('0 when nothing is stored yet.') };
const content = { evaluation: text, practice: text };

export const summaryChange = z
  .discriminatedUnion('action', [
    z.strictObject({ ...change, action: z.literal('draft'), ...content }),
    // Carries the text that the teacher approved, so nothing unseen is shared.
    z.strictObject({
      ...change,
      action: z.literal('share'),
      ...content,
      visibility: z.enum(['student', 'guardian', 'both']),
    }),
    z.strictObject({ ...change, action: z.literal('revoke') }),
  ])
  .refine((v) => v.action !== 'share' || !!(v.evaluation || v.practice))
  .describe('A shared summary needs an evaluation or a suggested practice.');
