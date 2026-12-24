import { z } from 'zod';
import { operation } from '../lessons/openapi';
import { summaryChange } from './contracts';

export const summary = z.strictObject({
  fullName: z.string(),
  subject: z.string(),
  startsAt: z.string(),
  plus: z.boolean().describe('Writing a draft and sharing need an active app membership.'),
  version: z.int().describe('0 when nothing is stored yet.'),
  evaluation: z.string(),
  practice: z.string(),
  visibility: z.enum(['private', 'student', 'guardian', 'both']).describe('Private means a draft.'),
});

export const summaryPaths = {
  '/lessons/{id}/summary': {
    get: operation('lessonSummary', ['id'], undefined, summary),
    post: operation('changeLessonSummary', ['id'], summaryChange),
  },
};
