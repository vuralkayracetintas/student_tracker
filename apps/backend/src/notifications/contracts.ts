import { z } from 'zod';

const clock = z.int().min(0).max(1439).nullable();
export const settings = z
  .strictObject({
    lessonLead: z.literal([5, 15, 30, 60, 1440]).nullable().describe('Minutes before the lesson. Null is off.'),
    homeworkLead: z.literal([180, 1440, 2880]).nullable().describe('Minutes before the due time. Null is off.'),
    payments: z.boolean().describe('Used only for the teacher.'),
    requests: z.boolean().describe('Not used for a guardian.'),
    quietStart: clock,
    quietEnd: clock,
  })
  .refine((v) => (v.quietStart === null) === (v.quietEnd === null))
  .refine((v) => v.quietStart === null || v.quietStart !== v.quietEnd)
  .describe('Quiet hours are minutes after midnight on the device. Both are null when off.');
export const read = z.strictObject({
  until: z.iso.datetime().describe('The "now" value of the list that was shown.'),
});
export type Settings = z.infer<typeof settings>;
