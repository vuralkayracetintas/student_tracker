import { test } from 'node:test';
import { equal, throws, deepStrictEqual } from 'node:assert/strict';
import { elapsed, effect, shift, checkHours } from '../src/lessons/rules';
import { lessonPaths } from '../src/lessons/openapi';

test('weekly slots keep local time across DST and reject gaps', () => {
  const zone = 'Europe/Berlin';
  equal(shift(new Date('2026-03-22T09:00Z'), zone, 604800000).toISOString(), '2026-03-29T08:00:00.000Z');
  throws(() => shift(new Date('2026-03-22T01:30Z'), zone, 604800000));
  throws(() =>
    checkHours(
      {
        workspaceId: 'x',
        zone: 'Europe/Istanbul',
        holidays: ['2026-03-23'],
        start: 0,
        end: 1440,
        weekdays: [1],
        gap: 0,
      },
      new Date('2026-03-22T21:10Z'),
      new Date('2026-03-22T22:10Z'),
    ),
  );
});
test('paused time is excluded, hourly kuruş round once, absence defaults to zero', () => {
  equal(elapsed({ elapsedMs: 1500n, runningSince: null }, new Date()), 1500);
  equal(elapsed({ elapsedMs: 1500n, runningSince: new Date(1000) }, new Date(1600)), 2100);
  const rate = { pricing: 'hourly', rate: 10001 };
  equal(effect(rate, 1800, true).amount, 5001n);
  equal(effect(rate, 1800, false).amount, 0n);
  equal(effect({ ...rate, rate: 99999999 }, 86399, true).amount, 2399972198n);
});
test('all lesson operations require a session', () => {
  for (const path of Object.values(lessonPaths))
    for (const op of Object.values(path)) {
      deepStrictEqual(op.security, [{ bearer: [] }]);
    }
});
