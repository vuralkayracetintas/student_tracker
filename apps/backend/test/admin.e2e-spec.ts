import { deepStrictEqual, equal, ok, rejects } from 'node:assert/strict';
import { randomBytes, randomUUID } from 'node:crypto';
import { afterEach, beforeEach, test } from 'node:test';
import { Role } from '@prisma/client';
import * as argon2 from 'argon2';
import { AdminService } from '../src/admin/admin.service';
import { manageAdmin } from '../src/admin/cli';
import { accountDetail, accounts, audit, overview } from '../src/admin/openapi';
import { adminIdle, adminLifetime } from '../src/admin/session';
import { totpCode, totpStep } from '../src/admin/totp';
import { Database } from '../src/auth/database';
import { openapi } from '../src/auth/openapi';
import { digest, secret } from '../src/auth/session';
import { createApp } from '../src/create-app';
import { hasPlus } from '../src/subscription/subscription.service';
import { subscription } from '../src/subscription/openapi';

const url = process.env.DD_TEST_DATABASE_URL;
const opts = { skip: !url && 'Set DD_TEST_DATABASE_URL for isolated PostgreSQL tests' };
let app: Awaited<ReturnType<typeof createApp>>;
let db: Database;
let base: string;
beforeEach(async () => {
  if (!url) return;
  const target = new URL(url);
  if (target.hostname !== '127.0.0.1' || target.pathname !== '/dd_test' || target.search) {
    throw new Error('Expected isolated local dd_test database');
  }
  process.env.DATABASE_URL = url;
  process.env.NODE_ENV = 'test';
  process.env.DD_ADMIN_KEY = randomBytes(32).toString('base64');
  app = await createApp();
  db = app.get(Database);
  await app.listen(0, '127.0.0.1');
  base = (await app.getUrl()) + '/api/v1';
});
afterEach(async () => {
  await app?.close();
});

async function send(token: string, method: string, path: string, data?: object) {
  return fetch(base + path, {
    method,
    headers: { 'content-type': 'application/json', ...(token && { authorization: 'Bearer ' + token }) },
    body: data && JSON.stringify(data),
  });
}
async function call(token: string, status: number, path: string, data?: object) {
  const res = await send(token, data ? 'POST' : 'GET', path, data);
  equal(res.status, status, path + ' returned ' + res.status);
  return status === 204 ? null : ((await res.json()) as any);
}

const address = () => randomUUID() + '@example.test';
async function user(email = address(), passwordHash = 'unused') {
  const token = secret();
  const { id } = await db.user.create({ data: { email, passwordHash } });
  await db.session.create({ data: { userId: id, digest: digest(token) } });
  return { token, id, email };
}
type Actor = Awaited<ReturnType<typeof user>>;

async function join(actor: Actor, workspaceId: string, role: Role) {
  const { id } = await db.membership.create({ data: { workspaceId, userId: actor.id } });
  const selection = { membershipId: id, role };
  await db.membershipRole.create({ data: selection });
  await db.session.update({ where: { digest: digest(actor.token) }, data: selection });
}
async function teacher(passwordHash?: string) {
  const actor = await user(address(), passwordHash);
  const area = await db.workspace.create({ data: { name: 'GizliAlan', ownerId: actor.id } });
  await join(actor, area.id, 'teacher');
  return { ...actor, areaId: area.id };
}
async function linked(areaId: string, role: Role) {
  const actor = await user();
  await join(actor, areaId, role);
  const student = await db.student.create({
    data: {
      workspaceId: areaId,
      requestId: secret(16),
      fullName: 'GizliÇocuk',
      searchName: 'gizli',
      subject: 'GizliDers',
      goal: 'GizliHedef',
    },
  });
  await db.invitation.create({
    data: {
      studentId: student.id,
      role,
      email: actor.email,
      codeDigest: secret(),
      expiresAt: days(1),
      acceptedAt: new Date(),
      acceptedById: actor.id,
    },
  });
  return { ...actor, studentId: student.id };
}

const days = (count: number) => new Date(Date.now() + count * 86400000);
const day = (count: number) => days(count).toISOString().slice(0, 10);

/** An open administrator session without the cost of a login. */
async function admin() {
  const email = address();
  const token = secret();
  const { id } = await db.admin.create({ data: { email, passwordHash: 'unused', totpSecret: 'A' } });
  await db.adminSession.create({ data: { adminId: id, digest: digest(token) } });
  return { id, email, token };
}
const detail = async (token: string, id: string) =>
  accountDetail.parse(await call(token, 200, '/admin/accounts/' + id));

test('login needs the password and an unused code', opts, async () => {
  const email = address();
  const created = (await manageAdmin(db, 'create', email))!;
  ok(created.uri.includes('secret=' + created.totp));
  await rejects(manageAdmin(db, 'create', email), /zaten var/);
  const step = totpStep(Date.now());
  const input = { email, password: created.password, code: totpCode(created.totp, step) };
  const refused = async (change: object) =>
    deepStrictEqual(await call('', 401, '/admin/login', { ...input, ...change }), { code: 'UNAUTHORIZED' });
  await refused({ password: 'wrong-password-1' });
  await refused({ code: totpCode(created.totp, step - 9) });
  await refused({ email: address() });
  await call('', 400, '/admin/login', { email, password: created.password });

  const { token } = await call('', 200, '/admin/login', input);
  deepStrictEqual(await call(token, 200, '/admin/me'), { email });
  // The same code and an earlier one are used up.
  await refused({});
  await refused({ code: totpCode(created.totp, step - 1) });
  const where = { admin: { email } };
  deepStrictEqual(
    (await db.auditEvent.findMany({ where, orderBy: { seq: 'asc' } })).map((e) => e.action),
    ['admin_created', 'login_failed', 'login_failed', 'login', 'login_failed', 'login_failed'],
  );

  const next = (await manageAdmin(db, 'reset', email))!;
  await call(token, 401, '/admin/me');
  const again = { email, password: next.password, code: totpCode(next.totp, step + 1) };
  const opened = await call('', 200, '/admin/login', again);
  await manageAdmin(db, 'disable', email);
  await call(opened.token, 401, '/admin/me');
  await refused({ password: next.password, code: totpCode(next.totp, totpStep(Date.now()) + 1) });
});

test('the setup key is stored sealed and needs DD_ADMIN_KEY', opts, async () => {
  const email = address();
  const { password, totp } = (await manageAdmin(db, 'create', email))!;
  const stored = await db.admin.findUniqueOrThrow({ where: { email } });
  ok(!JSON.stringify(stored).includes(totp));
  const attempt = () => ({ email, password, code: totpCode(totp, totpStep(Date.now())) });

  // A copy on another account, an unsealed value and another server key all fail alike.
  const other = address();
  const second = (await manageAdmin(db, 'create', other))!;
  await db.admin.update({ where: { email: other }, data: { totpSecret: stored.totpSecret } });
  await call('', 401, '/admin/login', { ...attempt(), email: other, password: second.password });
  await db.admin.update({ where: { email: other }, data: { totpSecret: totp } });
  await call('', 401, '/admin/login', { ...attempt(), email: other, password: second.password });
  const key = process.env.DD_ADMIN_KEY;
  process.env.DD_ADMIN_KEY = randomBytes(32).toString('base64');
  await call('', 401, '/admin/login', attempt());

  // Without a key nobody learns whether the account exists.
  delete process.env.DD_ADMIN_KEY;
  for (const target of [email, address()])
    deepStrictEqual(await call('', 503, '/admin/login', { ...attempt(), email: target }), {
      code: 'ADMIN_UNAVAILABLE',
    });
  await rejects(manageAdmin(db, 'reset', email), /DD_ADMIN_KEY/);
  await manageAdmin(db, 'disable', other);

  process.env.DD_ADMIN_KEY = key;
  await call('', 200, '/admin/login', attempt());
});

test('one code opens one session when two logins race', opts, async () => {
  const email = address();
  const { password, totp } = (await manageAdmin(db, 'create', email))!;
  const body = { email, password, code: totpCode(totp, totpStep(Date.now())) };
  const results = await Promise.all([1, 2, 3].map(() => send('', 'POST', '/admin/login', body)));
  deepStrictEqual(results.map((r) => r.status).sort(), [200, 401, 401]);
});

test('a session ends when idle, after its lifetime and on logout', opts, async () => {
  const change = async (data: object) => {
    const a = await admin();
    await db.adminSession.update({ where: { digest: digest(a.token) }, data });
    await call(a.token, 401, '/admin/me');
  };
  await change({ lastUsedAt: new Date(Date.now() - adminIdle - 1000) });
  await change({ createdAt: new Date(Date.now() - adminLifetime - 1000) });
  const a = await admin();
  equal((await send(a.token, 'POST', '/admin/logout')).status, 204);
  await call(a.token, 401, '/admin/me');
});

test('administrator and user sessions never open each other', opts, async () => {
  const a = await admin();
  const t = await teacher();
  let checked = 0;
  for (const [path, methods] of Object.entries(openapi.paths)) {
    for (const [method, op] of Object.entries(methods as Record<string, { security: object[] }>)) {
      if (!op.security.length) continue;
      const own = path.startsWith('/admin/');
      const target = path.replace(/\{version\}/, '1').replace(/\{\w+\}/g, randomUUID());
      const body = method === 'get' ? undefined : {};
      const res = await send(own ? t.token : a.token, method.toUpperCase(), target, body);
      equal(res.status, 401, method + ' ' + path);
      checked++;
    }
  }
  ok(checked > 70);
});

test('answers hold no name, lesson or payment of a teacher', opts, async () => {
  const a = await admin();
  const t = await teacher();
  const s = await linked(t.areaId, 'student');
  await db.ledgerEntry.create({
    data: {
      workspaceId: t.areaId,
      studentId: s.studentId,
      kind: 'payment',
      day: new Date('2026-12-01'),
      title: 'GizliÖdeme',
      note: 'GizliNot',
      amount: 987654,
      method: 'cash',
    },
  });
  await db.material.create({
    data: { workspaceId: t.areaId, kind: 'resource', title: 'GizliKaynak', text: 'GizliNot', url: '', type: 'not' },
  });
  await call(a.token, 200, `/admin/accounts/${t.id}/suspend`, { reason: 'Deneme' });
  for (const path of ['/admin/overview', '/admin/accounts', '/admin/audit', '/admin/accounts/' + t.id]) {
    const text = JSON.stringify(await call(a.token, 200, path));
    ok(!/Gizli|987654/.test(text), path);
    ok(!text.includes(s.email) && !text.includes(t.areaId) && !text.includes('passwordHash'), path);
  }
  // Student and guardian accounts exist only as a number.
  await call(a.token, 404, '/admin/accounts/' + s.id);
  await call(a.token, 404, `/admin/accounts/${s.id}/suspend`, { reason: 'Deneme' });
  equal(accounts.parse(await call(a.token, 200, '/admin/accounts?q=' + s.email)).total, 0);
});

test('accounts are searched, filtered and counted', opts, async () => {
  const a = await admin();
  const mark = secret(6);
  const people: Actor[] = [];
  for (let i = 0; i < 3; i++) {
    const t = await teacher();
    await db.user.update({ where: { id: t.id }, data: { email: `${mark}_${i}@example.test` } });
    people.push(t);
  }
  const [suspended, paid, gifted] = people;
  const area = await db.workspace.findUniqueOrThrow({ where: { ownerId: paid.id } });
  const guardian = await linked(area.id, 'guardian');
  await db.user.update({ where: { id: guardian.id }, data: { email: mark + '_g@example.test' } });
  await db.subscription.create({
    data: { userId: paid.id, plan: 'yearly', startsAt: days(-1), endsAt: days(300) },
  });
  for (const id of [paid.id, gifted.id])
    await call(a.token, 200, `/admin/accounts/${id}/gift`, { until: day(30), reason: 'Deneme' });
  await call(a.token, 200, `/admin/accounts/${suspended.id}/suspend`, { reason: 'Deneme' });

  const find = async (query: string) =>
    accounts.parse(await call(a.token, 200, `/admin/accounts?q=${encodeURIComponent(mark + query)}`));
  equal((await find('')).total, 3);
  equal((await find('_1@')).items[0].membership?.plan, 'yearly');
  equal((await find('%')).total, 0, 'Wildcards are plain characters');
  const status = async (value: string) =>
    accounts
      .parse(await call(a.token, 200, `/admin/accounts?q=${mark}&status=${value}`))
      .items.map((item) => item.id);
  deepStrictEqual(await status('suspended'), [suspended.id]);
  deepStrictEqual((await status('active')).sort(), [paid.id, gifted.id].sort());
  deepStrictEqual((await status('plus')).sort(), [paid.id, gifted.id].sort());
  await call(a.token, 400, '/admin/accounts?status=x');
  await call(a.token, 400, '/admin/accounts?page=0');
  await call(a.token, 400, '/admin/accounts?workspace=1');

  overview.parse(await call(a.token, 200, '/admin/overview'));
  // Other test files write at the same time, so only these accounts are counted.
  const counts = await app.get(AdminService).overview({ email: { startsWith: mark } });
  deepStrictEqual(counts, {
    teachers: 3, recent: 3, suspended: 1, monthly: 0, yearly: 1, gift: 1, students: 0, guardians: 1,
  });
});

test('a suspended teacher is signed out and the area is closed', opts, async () => {
  const a = await admin();
  const password = 'synthetic-password';
  const t = await teacher(await argon2.hash(password));
  const s = await linked(t.areaId, 'student');
  await call(s.token, 200, '/agenda');
  const path = '/admin/accounts/' + t.id;
  await call(a.token, 400, path + '/suspend', { reason: ' ' });
  const result = accountDetail.parse(await call(a.token, 200, path + '/suspend', { reason: 'Talep üzerine' }));
  equal(result.account.active, false);
  deepStrictEqual(
    result.events.map((e) => [e.action, e.admin, e.user?.email, e.reason]),
    [['suspend', a.email, t.email, 'Talep üzerine']],
  );
  await call(t.token, 401, '/me');
  const login = { email: t.email, password };
  await call('', 401, '/auth/login', login);
  // The linked account stays, but the area is gone from it.
  await call(s.token, 403, '/agenda');
  const me = await call(s.token, 200, '/me');
  deepStrictEqual([me.memberships, me.context], [[], null]);
  await call(a.token, 409, path + '/suspend', { reason: 'Tekrar' });

  await call(a.token, 200, path + '/restore', { reason: 'Çözüldü' });
  await call(a.token, 409, path + '/restore', { reason: 'Tekrar' });
  await call(t.token, 401, '/me');
  await call('', 200, '/auth/login', login);
  await call(s.token, 200, '/agenda');
  equal((await detail(a.token, t.id)).events.length, 2, 'A refused change leaves no record');
});

test('a gift opens Plus and never touches a purchase', opts, async () => {
  const a = await admin();
  const t = await teacher();
  const path = `/admin/accounts/${t.id}/gift`;
  const mine = async () => subscription.parse(await call(t.token, 200, '/subscription')).membership;
  const reason = 'Deneme';
  for (const until of [day(-2), day(400), 'yarın']) await call(a.token, 400, path, { until, reason });
  equal(await mine(), null);

  await call(a.token, 200, path, { until: day(10), reason });
  const { account } = accountDetail.parse(await call(a.token, 200, path, { until: day(20), reason }));
  const endsAt = day(20) + 'T20:59:59.999Z';
  deepStrictEqual(await mine(), { plan: 'gift', active: true, endsAt, renews: false });
  equal(account.giftEndsAt, endsAt);
  equal(await hasPlus(db, t.id), true);

  const purchase = { userId: t.id, plan: 'monthly' as const, startsAt: days(-1), endsAt: days(5), renews: true };
  await db.subscription.create({ data: purchase });
  equal((await mine())?.plan, 'monthly');
  equal((await detail(a.token, t.id)).account.giftEndsAt, endsAt);
  await call(a.token, 200, path + '/revoke', { reason });
  deepStrictEqual(await db.subscription.findUnique({ where: { userId: t.id } }), purchase);
  await call(a.token, 409, path + '/revoke', { reason });

  await db.subscription.delete({ where: { userId: t.id } });
  equal(await hasPlus(db, t.id), false);
  deepStrictEqual(
    (await detail(a.token, t.id)).events.map((e) => [e.action, e.endsAt]),
    [['gift_revoked', endsAt], ['gift', endsAt], ['gift', day(10) + 'T20:59:59.999Z']],
  );
  // A gift that ended closes Plus by itself.
  await db.plusGift.create({ data: { userId: t.id, startsAt: days(-9), endsAt: days(-1) } });
  equal(await hasPlus(db, t.id), false);
  equal((await mine())?.active, false);
});

test('the record of actions cannot be changed', opts, async () => {
  const a = await admin();
  const t = await teacher();
  await call(a.token, 200, `/admin/accounts/${t.id}/suspend`, { reason: 'Deneme' });
  const [latest] = audit.parse(await call(a.token, 200, '/admin/audit')).items;
  const where = { seq: latest.seq };
  await rejects(db.auditEvent.update({ where, data: { reason: 'x' } }), /append only/);
  await rejects(db.auditEvent.delete({ where }), /append only/);
});
