import { z } from 'zod';
import { operation } from '../lessons/openapi';
import * as c from './contracts';

const str = z.string();
const time = z.iso.datetime();
const reminder = z.strictObject({
  key: str.describe('Stable while the news stays the same.'),
  kind: z.enum(['lesson', 'due']),
  at: time,
  title: str,
  when: time,
});
export const feed = z.strictObject({
  now: time,
  settings: c.settings,
  items: z
    .array(
      reminder.extend({
        kind: z.enum([
          'lesson',
          'due',
          'request',
          'offer',
          'accepted',
          'rejected',
          'assigned',
          'handedIn',
          'reviewed',
          'overdue',
          'message',
        ]),
        person: str,
        when: time.nullable().describe('The lesson, due or message time.'),
        late: z.int().nonnegative().optional().describe('Full days overdue, only for "overdue".'),
        target: z.uuid().describe('The lesson for "lesson", the conversation for "message", otherwise the student.'),
        unread: z.boolean(),
      }),
    )
    .describe('The last 7 days, newest first.'),
  reminders: z.array(reminder).describe('Shown later by the device. Names no student.'),
});
export const done = z.strictObject({});

export const notificationPaths = {
  '/notifications': { get: operation('notifications', [], undefined, feed) },
  '/notifications/settings': { post: operation('saveNotificationSettings', [], c.settings, done) },
  '/notifications/read': { post: operation('readNotifications', [], c.read, done) },
};
