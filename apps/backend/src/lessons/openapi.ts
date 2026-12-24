import { z } from 'zod';
import * as c from './contracts';

const str = z.string(),
  int = z.int(),
  bool = z.boolean(),
  id = c.id;
const student = z.strictObject({ fullName: str, subject: str });
const summary = student.extend({
  id,
  studentId: id,
  startsAt: str,
  endsAt: str,
  zone: str,
  online: bool,
  location: str,
  status: z.enum(['planned', 'active', 'completed', 'postponed', 'cancelled']),
  pending: bool,
});
const calendar = z.strictObject({
  groups: z.array(z.strictObject({ id, name: str, subject: str, version: int })).optional(),
  items: z.array(summary),
  pending: z.array(summary),
  studentCount: int,
  students: z.array(student.extend({ id })),
  requests: z.array(
    z.strictObject({
      id,
      startsAt: str,
      minutes: int,
      zone: str,
      status: z.enum(['pending', 'proposed']),
      student,
    }),
  ),
  hours: z
    .strictObject({
      zone: str,
      weekdays: z.array(int),
      start: int,
      end: int,
      gap: int,
      holidays: z.array(str),
    })
    .nullable(),
});
const detail = summary.extend({
  groupName: str.optional(),
  homework: z.array(str).optional(),
  checks: z.array(str).optional(),
  participants: z
    .array(z.strictObject({ id, version: int, pricing: str, fullName: str, attended: bool.optional() }))
    .optional(),
  notes: z.array(
    z.strictObject({
      id,
      text: str,
      visibility: c.note.shape.visibility.removeDefault(),
      hasAttachment: bool,
    }),
  ),
  previous: z.array(z.strictObject({ text: str })),
  topics: z.array(z.strictObject({ startsAt: str, topic: str })).optional(),
  topic: str.optional(),
  summary: z
    .strictObject({ evaluation: str, practice: str })
    .optional()
    .describe('Approved by the teacher for the reading role. Never sent to the teacher here.'),
  attended: bool.optional(),
  version: int.optional(),
  series: bool.optional(),
  hasMakeup: bool.optional(),
  running: bool.optional(),
  seconds: int.optional(),
  pricing: str.optional(),
  rate: int.optional(),
  amount: int.optional(),
  credits: int.optional(),
  billable: bool.optional(),
  evaluation: str.optional(),
  goal: str.optional(),
});

const content = (schema: z.ZodType) => ({
  'application/json': { schema: z.toJSONSchema(schema, { io: 'input' }) },
});
export function operation(
  operationId: string,
  params: string[],
  body?: z.ZodType,
  result: z.ZodType = c.writeResult,
) {
  const errors: Record<string, string[]> = {
    400: ['INVALID_INPUT', 'REQUEST_FAILED'],
    401: ['UNAUTHORIZED'],
    403: ['CONTEXT_FORBIDDEN'],
    404: ['LESSON_NOT_FOUND'],
    409: ['LESSON_CONFLICT', 'REQUEST_CONFLICT', 'UNAVAILABLE', 'PACKAGE_EMPTY', 'DURATION_REQUIRED', 'PLUS_REQUIRED'],
    413: ['PAYLOAD_TOO_LARGE'],
    429: ['RATE_LIMITED'],
    500: ['REQUEST_FAILED'],
    503: ['DATABASE_UNAVAILABLE'],
  };
  return {
    operationId,
    security: [{ bearer: [] }],
    parameters: params.map((name) => ({
      name,
      in: ['from', 'until', 'before'].includes(name) ? 'query' : 'path',
      required: name !== 'until' && name !== 'before',
      schema: z.toJSONSchema(
        ['from', 'until'].includes(name) ? c.range.shape.from : name === 'version' ? z.int().positive() : id,
      ),
    })),
    ...(body && { requestBody: { required: true, content: content(body) } }),
    responses: {
      [body ? 201 : 200]: { description: 'Başarılı', content: content(result) },
      ...Object.fromEntries(
        Object.entries(errors).map(([code, values]) => [
          code,
          {
            description: values.join(', '),
            content: content(
              code === '409'
                ? z.strictObject({ code: z.enum(values), lessonIds: z.array(id).optional() })
                : z.strictObject({ code: z.enum(values) }),
            ),
          },
        ]),
      ),
    },
  };
}
export const lessonPaths = {
  '/lessons': {
    get: operation('calendar', ['from', 'until'], undefined, calendar),
    post: operation('planLesson', [], c.plan),
  },
  '/lessons/hours': { post: operation('setAvailability', [], c.availability) },
  '/lessons/requests': { post: operation('requestLesson', [], c.request) },
  '/lessons/requests/{id}': { post: operation('answerRequest', ['id'], c.answer) },
  '/lessons/{id}': { get: operation('lesson', ['id'], undefined, detail) },
  '/lessons/{id}/transition': { post: operation('transitionLesson', ['id'], c.transition) },
  '/lessons/{id}/notes': { post: operation('addNote', ['id'], c.note) },
  '/lessons/{id}/notes/{noteId}/attachment': {
    get: operation('attachment', ['id', 'noteId'], undefined, z.strictObject({ attachment: str })),
  },
  '/lessons/{id}/complete': { post: operation('completeLesson', ['id'], c.complete) },
  '/lessons/{id}/attendance': { post: operation('groupAttendance', ['id'], c.attendance) },
  '/lessons/{id}/correct': { post: operation('correctLesson', ['id'], c.correct) },
};
