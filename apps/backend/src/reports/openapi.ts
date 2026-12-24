import { z } from 'zod';
import { view } from '../learning/openapi';
import { operation } from '../lessons/openapi';

export const report = z.strictObject({
  record: view
    .omit({ requests: true, plan: true, practice: true })
    .describe('The same record a linked guardian reads. Only this part may be exported.'),
  remarks: z
    .array(z.strictObject({ lessonId: z.uuid(), startsAt: z.string(), evaluation: z.string(), goal: z.string() }))
    .describe('Private to the teacher. Newest first.'),
  focus: z
    .array(
      z.strictObject({
        month: z.string(),
        weeks: z.array(z.int()).length(5).describe('Seconds on days 1-7, 8-14, 15-21, 22-28 and 29-31.'),
      }),
    )
    .nullable()
    .describe('Weekly focus totals, newest month first. Null when no student account is linked.'),
});

export const reportPaths = {
  '/reports/students/{id}': { get: operation('studentReport', ['id'], undefined, report) },
};
