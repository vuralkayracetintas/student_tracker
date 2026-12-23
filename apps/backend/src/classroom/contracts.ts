import { z } from 'zod';

const key = z.uuid();
const version = z.int().nonnegative();
export const entryVersion = z.coerce.number().int().positive().max(2147483647);
export const title = z.string().trim().min(1).max(120);
export const text = z.string().trim().max(1000);
const type = z.enum(['questions', 'pages', 'photo', 'file', 'video', 'revision', 'exam']);
export const groupTarget = { groupId: key, groupVersion: version };
export const group = z.strictObject({
  key,
  name: title,
  subject: title.max(80),
  students: z
    .array(key)
    .min(1)
    .max(100)
    .refine((ids) => ids.length === new Set(ids).size)
    .describe('1-100 distinct student UUIDs in the same workspace.'),
});
export const editGroup = group.extend({ version });
export const picture = z
  .string()
  .min(4)
  .max(80000)
  .pipe(z.base64())
  .refine((value) => {
    const bytes = Buffer.from(value, 'base64');
    return (
      bytes.subarray(0, 3).equals(Buffer.from('ffd8ff', 'hex')) ||
      bytes.subarray(0, 8).equals(Buffer.from('89504e470d0a1a0a', 'hex'))
    );
  })
  .describe('Base64-encoded JPEG or PNG image (magic header verified, max 60 KB decoded).');
const content = { title, text, type };
export const material = z
  .strictObject({
    key,
    ...content,
    kind: z.enum(['resource', 'template', 'file']),
    studentId: key.optional(),
    url: z
      .union([
        z.literal(''),
        z
          .url({ protocol: /^https$/ })
          .max(1000)
          .refine((value) => {
            const url = new URL(value);
            return !url.username && !url.password;
          }),
      ])
      .describe('Empty string or HTTPS URL without embedded username/password.'),
    image: picture.optional(),
  })
  .refine((v) => (v.kind === 'file') === !!v.studentId)
  .describe('studentId is required when kind is "file" and forbidden for "resource" or "template".');
export const lessonWork = z.strictObject({ ...content, dueAt: z.iso.datetime() });
const assignmentFields = { key, ...lessonWork.shape, materialId: key.optional() };
export const assignment = z.union([
  z.strictObject({ ...assignmentFields, studentId: key }),
  z.strictObject({ ...assignmentFields, ...groupTarget }),
]);
const count = z.int().min(0).max(100000).optional();
export const review = z.union([
  z.strictObject({ key, version, status: z.literal('submitted') }),
  z.strictObject({
    key,
    version,
    status: z.enum(['revise', 'completed']),
    feedback: text,
    correct: count,
    wrong: count,
    blank: count,
  }),
]);
