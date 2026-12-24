import { z } from 'zod';
import { operation } from '../lessons/openapi';
import * as c from './contracts';

const str = z.string();
const id = z.uuid();
const message = z.strictObject({
  id,
  mine: z.boolean(),
  text: str.describe('Empty after the message was taken back.'),
  hasImage: z.boolean(),
  withdrawn: z.boolean(),
  createdAt: z.iso.datetime(),
});
const thread = z.strictObject({
  id,
  role: z.enum(['student', 'guardian']).describe('The account that the teacher writes to.'),
  fullName: str.describe('The student of the link.'),
  subject: str,
  workspace: str,
  email: str.optional().describe('The linked account. Returned only to the teacher.'),
});
export const threads = z.strictObject({
  threads: z
    .array(thread.extend({ last: message.nullable(), unread: z.int().nonnegative() }))
    .describe('Newest conversation first, then links without a message.'),
});
export const conversation = z.strictObject({
  thread,
  items: z.array(message).describe('At most 50, oldest first.'),
  more: z.boolean().describe('Older messages exist.'),
});
const done = z.strictObject({});

export const messagePaths = {
  '/messages': { get: operation('conversations', [], undefined, threads) },
  '/messages/{id}': {
    get: operation('conversation', ['id', 'before'], undefined, conversation),
    post: operation('sendMessage', ['id'], c.send),
  },
  '/messages/{id}/seen': { post: operation('markMessagesSeen', ['id'], c.seen, done) },
  '/messages/{id}/{messageId}/withdraw': {
    post: operation('withdrawMessage', ['id', 'messageId'], c.withdraw, done),
  },
  '/messages/{id}/{messageId}/image': {
    get: operation('messageImage', ['id', 'messageId'], undefined, z.strictObject({ image: str })),
  },
};
