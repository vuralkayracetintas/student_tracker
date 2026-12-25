import { z } from 'zod';
import { operation } from '../lessons/openapi';

const time = z.iso.datetime();
export const agenda = z
  .strictObject({
    lessons: z
      .array(
        z.strictObject({
          id: z.uuid(),
          startsAt: time,
          endsAt: time,
          done: z.boolean(),
          title: z.string().describe('The subject.'),
          person: z.string().describe('The student, or the group for the teacher.'),
        }),
      )
      .describe('The last 7 and the next 60 days, without cancelled and postponed lessons.'),
    tasks: z
      .array(z.strictObject({ title: z.string(), dueAt: time, person: z.string() }))
      .describe('Homework to check for the teacher, open homework for the others.'),
  })
  .describe('Source of the phone calendar and the home screen widget. The phone removes names unless the user shows them.');

export const agendaPaths = { '/agenda': { get: operation('agenda', [], undefined, agenda) } };
