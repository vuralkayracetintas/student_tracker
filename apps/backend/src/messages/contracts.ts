import { z } from 'zod';
import { picture, text } from '../classroom/contracts';
import { id } from '../lessons/contracts';

export const send = z
  .strictObject({ key: id, text, image: picture.optional() })
  .refine((v) => !!(v.text || v.image))
  .describe('A message needs a text or an image.');
export const seen = z.strictObject({ until: id.describe('The newest message on the screen.') });
export const withdraw = z.strictObject({});
export const page = z.strictObject({ before: id.optional().describe('Returns older messages than this one.') });
