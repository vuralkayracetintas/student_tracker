import { equal, notEqual, throws } from 'node:assert/strict';
import { test } from 'node:test';
import { randomBytes } from 'node:crypto';
import { endOfDay } from '../src/admin/contracts';
import { adminKey, seal, unseal } from '../src/admin/secret-box';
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

test('a sealed text opens only with its key and for its owner', () => {
  const key = randomBytes(32);
  const sealed = seal(key, 'a@example.test', 'SECRET');
  equal(unseal(key, 'a@example.test', sealed), 'SECRET');
  notEqual(seal(key, 'a@example.test', 'SECRET'), sealed);
  equal(unseal(key, 'b@example.test', sealed), undefined);
  equal(unseal(randomBytes(32), 'a@example.test', sealed), undefined);
  const changed = Buffer.from(sealed, 'base64');
  changed[changed.length - 1] ^= 1;
  equal(unseal(key, 'a@example.test', changed.toString('base64')), undefined);
  for (const plain of ['', 'A', 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ']) equal(unseal(key, 'a@example.test', plain), undefined);
});

test('DD_ADMIN_KEY is optional but must be exactly 32 bytes', () => {
  equal(adminKey(''), undefined);
  equal(adminKey(randomBytes(32).toString('base64'))?.length, 32);
  for (const value of ['short', randomBytes(31).toString('base64'), randomBytes(32).toString('hex')])
    throws(() => adminKey(value), /DD_ADMIN_KEY/);
});
