import { equal, notEqual } from 'node:assert/strict';
import { test } from 'node:test';
import { endOfDay } from '../src/admin/contracts';
import { totpCode, totpMatch, totpSecret, totpStep } from '../src/admin/totp';

test('codes follow the RFC 6238 vectors', () => {
  // The ASCII secret 12345678901234567890 of the RFC in base32.
  const key = 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ';
  for (const [seconds, code] of [
    [59, '287082'],
    [1111111109, '081804'],
    [1234567890, '005924'],
    [20000000000, '353130'],
  ] as const) {
    equal(totpCode(key, totpStep(seconds * 1000)), code);
    equal(totpMatch(key, code, seconds * 1000 + 30_000), totpStep(seconds * 1000));
    equal(totpMatch(key, code, seconds * 1000 + 90_000), undefined);
  }
  equal(totpSecret().length, 32);
  notEqual(totpSecret(), totpSecret());
});

test('a gift lasts through its last day in Türkiye', () => {
  equal(endOfDay('2027-01-31').toISOString(), '2027-01-31T20:59:59.999Z');
});
