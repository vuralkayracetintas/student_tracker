import { deepStrictEqual, equal, ok } from 'node:assert/strict';
import { after, before, test } from 'node:test';
import { setTimeout as delay } from 'node:timers/promises';
import { Mailbox } from '../src/auth/mailbox';
import { randomUUID } from 'node:crypto';
import { mkdtemp, readdir, readFile, unlink, rmdir } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { createApp } from '../src/create-app';
import { Database } from '../src/auth/database';
import { digest, idleLimit, secret } from '../src/auth/session';

const url = process.env.DD_TEST_DATABASE_URL;
let app: Awaited<ReturnType<typeof createApp>>;
let db: Database;
let base: string;
let dir: string;
const email = () => randomUUID() + '@example.test';
const password = secret(12);

before(async () => {
  if (!url) return;
  const target = new URL(url);
  if (target.hostname !== '127.0.0.1' || target.pathname !== '/dd_test' || target.search) {
    throw new Error('Expected isolated local dd_test database');
  }
  process.env.DATABASE_URL = url;
  process.env.NODE_ENV = 'test';
  dir = await mkdtemp(join(tmpdir(), 'dd-mail-'));
  process.env.DD_MAIL_DIR = dir;
  process.env.DD_TRUSTED_PROXIES = '127.0.0.1';
  app = await createApp();
  db = app.get(Database);
  await app.listen(0, '127.0.0.1');
  base = (await app.getUrl()) + '/api/v1';
});

after(async () => {
  await app?.close();
  if (dir) {
    for (const file of await readdir(dir)) await unlink(join(dir, file));
    await rmdir(dir);
  }
});

async function request(path: string, body?: object, token?: string, ip = '192.0.2.1') {
  const res = await fetch(base + path, {
    method: path === '/me' ? 'GET' : path === '/me/context' ? 'PUT' : 'POST',
    headers: {
      'x-forwarded-for': ip,
      'content-type': 'application/json',
      ...(token && { authorization: 'Bearer ' + token }),
    },
    body: body && JSON.stringify(body),
  });
  equal(res.headers.get('cache-control'), 'no-store');
  if (res.status >= 500) ok(res.headers.get('x-request-id'));
  const raw = await res.text();
  ok(!raw.includes(password) && !raw.includes('passwordHash'));
  return { status: res.status, data: raw ? JSON.parse(raw) : null };
}

async function mail(address: string) {
  for (let i = 0; i < 200; i++) {
    for (const file of await readdir(dir)) {
      const path = join(dir, file);
      const content = await readFile(path, 'utf8');
      if (!content.endsWith('}')) continue;
      const message = JSON.parse(content);
      if (message.email === address) {
        await unlink(path);
        return message.code as string;
      }
    }
    await delay(10);
  }
  throw new Error('Missing test mail');
}

async function verified() {
  const address = email();
  const creds = { email: address, password };
  deepStrictEqual(await request('/auth/register', creds), { status: 202, data: null });
  const code = await mail(address);
  equal((await request('/auth/verify-email', { code, password })).status, 204);
  return creds;
}

async function login(creds: object): Promise<string> {
  const result = await request('/auth/login', creds);
  equal(result.status, 200);
  return result.data.token;
}
const opts = { skip: !url && 'Set DD_TEST_DATABASE_URL for isolated PostgreSQL tests' };

test(
  'verification, purpose, expiration, single use and recovery across devices',
  opts,
  async () => {
    const creds = { email: email(), password };
    equal((await request('/auth/register', creds)).status, 202);
    const code = await mail(creds.email);
    equal((await request('/auth/login', creds)).status, 401);
    equal((await request('/auth/password/reset', { code, password })).status, 400);
    const results = await Promise.all([1, 2].map(() => request('/auth/verify-email', { code, password })));
    deepStrictEqual(results.map((r) => r.status).sort(), [204, 400]);
    deepStrictEqual(await request('/auth/register', creds), { status: 202, data: null });
    const a = await login(creds);
    const b = await login(creds);
    const forgot = (email: string) => request('/auth/password/forgot', { email });
    deepStrictEqual(await forgot(email()), await forgot(creds.email));
    const expired = await mail(creds.email);
    await db.challenge.update({
      where: { digest: digest(expired) },
      data: { expiresAt: new Date(0) },
    });
    equal((await request('/auth/password/reset', { code: expired, password })).status, 400);
    await forgot(creds.email);
    const reset = { code: await mail(creds.email), password: secret(16) };
    equal((await request('/me', undefined, a)).status, 200);
    equal((await request('/auth/password/reset', reset)).status, 204);
    equal((await request('/auth/password/reset', reset)).status, 400);
    for (const token of [a, b]) equal((await request('/me', undefined, token)).status, 401);
    equal((await request('/auth/login', creds)).status, 401);
    await login({ ...creds, password: reset.password });
  },
);

test('verification requires the password for that exact pending registration', opts, async () => {
  const address = email();
  const first = { email: address, password: secret(16) };
  const second = { email: address, password };
  equal((await request('/auth/register', first)).status, 202);
  const earlier = await mail(address);
  equal((await request('/auth/register', second)).status, 202);
  const later = await mail(address);
  const verify = (code: string, password?: string) =>
    request('/auth/verify-email', { code, password });
  equal((await verify(earlier, password)).status, 400);
  equal((await verify(later)).status, 400);
  equal(await db.user.count({ where: { email: address } }), 0);
  equal((await verify(later, password)).status, 204);
  equal((await verify(earlier, first.password)).status, 400);
  equal((await request('/auth/login', first)).status, 401);
  await login(second);
});

test('ownership, role pairs, revocation and per-device context', opts, async () => {
  const user = await verified();
  const a = await login(user);
  const b = await login(user);
  const before = (await request('/me', undefined, a)).data;
  deepStrictEqual(before.memberships, []);
  equal(before.context, null);
  equal((await request('/workspaces', { name: 'A', role: 'teacher' }, a)).status, 400);
  const results = await Promise.all(['A', 'A2'].map((name) => request('/workspaces', { name }, a)));
  deepStrictEqual(results.map((r) => r.status).sort(), [201, 409]);
  const me = (await request('/me', undefined, a)).data;
  equal(me.memberships.length, 1);
  const owner = { membershipId: me.memberships[0].id, role: 'teacher' };
  const other = await db.user.create({ data: { email: email(), passwordHash: 'fixture' } });
  const space = await db.workspace.create({ data: { ownerId: other.id, name: 'B' } });
  const link = await db.membership.create({
    data: {
      workspaceId: space.id,
      userId: me.user.id,
      roles: { create: [{ role: 'guardian' }, { role: 'teacher' }] },
    },
  });
  const foreign = await db.membership.create({
    data: { workspaceId: space.id, userId: other.id, roles: { create: { role: 'teacher' } } },
  });
  const attached = (await request('/me', undefined, a)).data.memberships;
  deepStrictEqual(attached.find((m: { id: string }) => m.id === link.id).roles, ['guardian']);
  const choose = (choice: object) => request('/me/context', choice, a);
  equal((await choose(owner)).status, 200);
  equal((await choose({ ...owner, membershipId: foreign.id })).status, 403);
  equal((await choose({ ...owner, role: 'admin' })).status, 400);
  equal((await choose({ ...owner, membershipId: link.id })).status, 403);
  equal((await choose({ ...owner, membershipId: randomUUID() })).status, 403);
  deepStrictEqual((await request('/me', undefined, a)).data.context, owner);
  const guardian = { membershipId: link.id, role: 'guardian' };
  deepStrictEqual((await choose(guardian)).data, guardian);
  equal((await request('/me', undefined, b)).data.context, null);
  await db.membership.update({ where: { id: link.id }, data: { active: false } });
  equal((await choose(guardian)).status, 403);
  const current = (await request('/me', undefined, a)).data;
  equal(current.context, null);
  equal(current.memberships.length, 1);
  equal((await request('/auth/logout', {}, a)).status, 204);
  equal((await request('/me', undefined, a)).status, 401);
  equal((await request('/me', undefined, b)).status, 200);
  await db.session.update({
    where: { digest: digest(b) },
    data: { lastUsedAt: new Date(Date.now() - idleLimit) },
  });
  equal((await request('/me', undefined, b)).status, 401);
});

test('inactivity is per session and expires at exactly 30 days', opts, async (t) => {
  const user = await db.user.create({ data: { email: email(), passwordHash: 'fixture' } });
  const start = Date.now();
  const [a, b] = [secret(), secret()];
  await db.session.createMany({
    data: [a, b].map((token) => ({
      digest: digest(token), userId: user.id, lastUsedAt: new Date(start),
    })),
  });
  t.mock.timers.enable({ apis: ['Date'], now: start + idleLimit - 1 });
  equal((await request('/me', undefined, a)).status, 200);
  t.mock.timers.tick(1);
  equal((await request('/me', undefined, b)).status, 401);
  equal((await request('/me', undefined, a)).status, 200);
  t.mock.timers.tick(1);
  equal((await request('/me', undefined, b)).status, 401);
});

test('failed membership write leaves no workspace or teacher grant', opts, async () => {
  const person = await db.user.create({ data: { email: email(), passwordHash: 'fixture' } });
  const where = { ownerId: person.id };
  const missing = randomUUID();
  const result = await db.workspace
    .create({
      data: {
        name: 'rollback',
        ownerId: person.id,
        memberships: {
          create: {
            userId: missing,
            roles: { create: { role: 'teacher' } },
          },
        },
      },
    })
    .catch((error: unknown) => error);
  ok(result instanceof Error);
  equal(await db.workspace.count({ where }), 0);
  equal(await db.membership.count({ where: { userId: missing } }), 0);
});

test('mail disabled does not distinguish known from unknown accounts', opts, async () => {
  const account = await verified();
  delete process.env.DD_MAIL_DIR;
  try {
    const res = await request('/auth/password/forgot', { email: account.email });
    equal(res.status, 503);
    deepStrictEqual(await request('/auth/password/forgot', { email: email() }), res);
  } finally {
    process.env.DD_MAIL_DIR = dir;
  }
});

test('202 never waits on delivery for either address or purpose', opts, async (t) => {
  const address = email();
  await db.user.create({ data: { email: address, passwordHash: 'fixture' } });
  const unknown = email();
  let release!: () => void;
  const gate = new Promise<void>((resolve) => { release = resolve; });
  const delayed = t.mock.method(app.get(Mailbox), 'deliver', async () => gate);
  try {
    const responses = Promise.all([address, unknown].flatMap((email) => [
      request('/auth/password/forgot', { email }),
      request('/auth/register', { email, password }),
    ]));
    const result = await Promise.race([responses, delay(3000, null, { ref: false })]);
    deepStrictEqual(result, Array(4).fill({ status: 202, data: null }));
    for (let i = 0; i < 100 && delayed.mock.callCount() < 2; i++) await delay(10);
    equal(delayed.mock.callCount(), 2);
  } finally {
    release();
  }
});

test('address limit survives different trusted client IPs and case changes', opts, async () => {
  const address = email();
  for (const path of ['/auth/login', '/auth/password/forgot', '/auth/register']) {
    for (let i = 0; i <= 10; i++) {
      const email = i % 2 ? address : ' ' + address.toUpperCase() + ' ';
      const body = path.endsWith('forgot') ? { email } : { email, password };
      const res = await request(path, body, undefined, '198.51.100.' + (i + 1));
      equal(res.status, i === 10 ? 429 : path.endsWith('login') ? 401 : 202);
    }
  }
  const res = await request('/auth/password/forgot', { email: email() }, undefined, '198.51.100.11');
  equal(res.status, 202);
});

test('a concurrent password reset leaves no usable old-password session', opts, async () => {
  const creds = { email: email(), password };
  const send = (path: string, body: object) => request(path, body, undefined, '203.0.113.11');
  equal((await send('/auth/register', creds)).status, 202);
  equal((await send('/auth/verify-email', { code: await mail(creds.email), password })).status, 204);
  await send('/auth/password/forgot', { email: creds.email });
  const code = await mail(creds.email);
  const [login, reset] = await Promise.all([
    send('/auth/login', creds),
    send('/auth/password/reset', { code, password: secret(16) }),
  ]);
  equal(reset.status, 204);
  ok(login.status === 200 || login.status === 401);
  if (login.status === 200) equal((await request('/me', undefined, login.data.token)).status, 401);
  equal((await send('/auth/login', creds)).status, 401);
});

test('verification attempts are limited per code across distinct trusted client IPs', opts, async () => {
  const code = secret(16);
  for (let i = 0; i <= 10; i++) {
    const res = await request('/auth/verify-email', { code, password }, undefined, '192.0.2.' + (20 + i));
    equal(res.status, i === 10 ? 429 : 400);
  }
});

test('five simultaneous valid logins survive a brief burst', opts, async () => {
  const creds = await verified();
  const results = await Promise.all(Array.from({ length: 5 }, () =>
    request('/auth/login', creds, undefined, '203.0.113.55'),
  ));
  deepStrictEqual(results.map(({ status }) => status), [200, 200, 200, 200, 200]);
  equal(new Set(results.map(({ data }) => data.token)).size, 5);
});

test('forwarding is disabled by default and shutdown bounds a hanging delivery', opts, async (t) => {
  const previous = process.env.DD_TRUSTED_PROXIES;
  delete process.env.DD_TRUSTED_PROXIES;
  const direct = await createApp().finally(() => {
    if (previous !== undefined) process.env.DD_TRUSTED_PROXIES = previous;
  });
  await direct.listen(0, '127.0.0.1');
  const endpoint = (await direct.getUrl()) + '/api/v1/auth/';
  let closing: Promise<void> | undefined;
  try {
    for (let i = 0; i <= 10; i++) {
      const res = await fetch(endpoint + 'login', {
        method: 'POST',
        headers: { 'content-type': 'application/json', 'x-forwarded-for': '192.0.2.' + (i+1) },
        body: '{}',
      });
      equal(res.status, i === 10 ? 429 : 400);
      await res.text();
    }
    let started!: () => void;
    const running = new Promise<void>((resolve) => { started = resolve; });
    let aborted = false;
    t.mock.method(direct.get(Mailbox), 'deliver',
      async (_address: string, _purpose: string, _code: string, signal: AbortSignal) => {
        started();
        await new Promise<void>((resolve) => {
          signal.addEventListener('abort', () => { aborted = true; resolve(); }, { once: true });
        });
      });
    const res = await fetch(endpoint + 'register', {
      method: 'POST',
      headers: { 'content-type': 'application/json' },
      body: JSON.stringify({ email: email(), password }),
    });
    equal(res.status, 202);
    await res.text();
    const deadline = () => delay(6000, false, { ref: false });
    equal(await Promise.race([running.then(() => true), deadline()]), true);
    closing = direct.close();
    equal(await Promise.race([closing.then(() => true), deadline()]), true);
    equal(aborted, true);
  } finally {
    if (!closing) await direct.close();
  }
});

test('invalid recovery attempts are throttled', opts, async () => {
  for (let i = 0; i < 11; i++) {
    const res = await request('/auth/password/forgot', {}, undefined, '203.0.113.20');
    equal(res.status, i === 10 ? 429 : 400);
  }
});
