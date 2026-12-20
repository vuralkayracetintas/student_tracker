import { equal, throws } from 'node:assert/strict';
import { test } from 'node:test';
import { parsePort } from '../src/port';

test('the default port applies only when PORT is unset', () => {
  equal(parsePort(undefined), 3000);
  equal(parsePort('1'), 1);
  equal(parsePort('8080'), 8080);
  equal(parsePort('65535'), 65535);
});

test('invalid PORT values are rejected before listening', () => {
  for (const value of ['', ' ', 'abc', '0', '-1', '1.5', '1e3', '0x50', '65536']) {
    throws(() => parsePort(value), /PORT/, JSON.stringify(value));
  }
});
