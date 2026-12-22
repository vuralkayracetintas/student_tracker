import { equal, ok } from 'node:assert/strict';
import { test } from 'node:test';
import { inviteRole, newCode, redeem } from '../src/invitations/code';

test('invitation input accepts only a canonical code without authority claims', () => {
  const code = newCode();
  ok(redeem.safeParse({ code }).success);
  for (const value of ['', '0'.repeat(16), code + 'A', code.slice(1), null]) {
    equal(redeem.safeParse({ code: value }).success, false);
  }
  for (const field of ['userId', 'role', 'email', 'studentId', 'workspaceId', 'membershipId']) {
    equal(redeem.safeParse({ code, [field]: 'teacher' }).success, false);
  }
  equal(inviteRole.safeParse('teacher').success, false);
  for (const role of ['student', 'guardian']) ok(inviteRole.safeParse(role).success);
});
