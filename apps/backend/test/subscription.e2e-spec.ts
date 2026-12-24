import { deepStrictEqual, equal, rejects } from 'node:assert/strict';
import { randomUUID } from 'node:crypto';
import { afterEach, beforeEach, test } from 'node:test';
import { Role } from '@prisma/client';
import { createApp } from '../src/create-app';
import { Database } from '../src/auth/database';
import { digest, secret } from '../src/auth/session';
import { overview, statement } from '../src/finance/openapi';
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
  app = await createApp();
  db = app.get(Database);
  await app.listen(0, '127.0.0.1');
  base = (await app.getUrl()) + '/api/v1';
});
afterEach(async () => {
  await app?.close();
});

const future = '2099-01-05T09:00:00.000Z';

async function call(token: string, status: number, path: string, data?: object) {
  const res = await fetch(base + path, {
    method: data ? 'POST' : 'GET',
    headers: { 'content-type': 'application/json', authorization: 'Bearer ' + token },
    body: data && JSON.stringify(data),
  });
  equal(res.status, status, path + ' returned ' + res.status);
  return (await res.json()) as any;
}
const write = (token: string, status: number, path: string, data: object) =>
  call(token, status, path, { key: randomUUID(), ...data });

async function account() {
  const token = secret();
  const user = await db.user.create({
    data: { email: randomUUID() + '@example.test', passwordHash: 'unused' },
  });
  await db.session.create({ data: { userId: user.id, digest: digest(token) } });
  return { token, userId: user.id };
}
type Actor = Awaited<ReturnType<typeof account>>;

async function teacher() {
  const actor = await account();
  const area = await db.workspace.create({ data: { name: 'Test', ownerId: actor.userId } });
  await join(actor, area.id, 'teacher');
  const child = (fullName: string) =>
    db.student.create({
      data: {
        workspaceId: area.id,
        requestId: secret(16),
        fullName,
        searchName: fullName,
        subject: 'Fen',
        goal: 'Özel hedef',
      },
    });
  return { ...actor, areaId: area.id, child };
}

async function join(actor: Actor, workspaceId: string, role: Role) {
  const membership = await db.membership.upsert({
    where: { workspaceId_userId: { workspaceId, userId: actor.userId } },
    create: { workspaceId, userId: actor.userId },
    update: {},
  });
  const selection = { membershipId: membership.id, role };
  await db.membershipRole.upsert({
    where: { membershipId_role: selection },
    create: selection,
    update: {},
  });
  await db.session.update({ where: { digest: digest(actor.token) }, data: selection });
}

async function link(actor: Actor, student: { id: string; workspaceId: string }, role: Role) {
  await join(actor, student.workspaceId, role);
  return db.invitation.create({
    data: {
      studentId: student.id,
      role,
      email: 'linked@example.test',
      codeDigest: secret(),
      expiresAt: new Date(future),
      acceptedAt: new Date(),
      acceptedById: actor.userId,
    },
  });
}

const days = (count: number) => new Date(Date.now() + count * 86400000);
const read = async (actor: Actor) =>
  subscription.parse(await call(actor.token, 200, '/subscription')).membership;

test('a membership belongs to one teacher and lasts until its period ends', opts, async () => {
  const t = await teacher(),
    other = await teacher();
  equal(await read(t), null);

  const endsAt = days(20);
  await db.subscription.create({
    data: { userId: t.userId, plan: 'monthly', startsAt: days(-10), endsAt },
  });
  const current = { plan: 'monthly', active: true, endsAt: endsAt.toISOString(), renews: true };
  deepStrictEqual(await read(t), current);
  equal(await read(other), null);

  // A cancellation stops the renewal, not the paid period.
  const where = { userId: t.userId };
  await db.subscription.update({ where, data: { renews: false } });
  deepStrictEqual(await read(t), { ...current, renews: false });
  await db.subscription.update({ where, data: { endsAt: days(-1) } });
  equal((await read(t))?.active, false);

  await rejects(db.subscription.update({ where, data: { endsAt: days(-10.5) } }));
});

test('students, guardians and signed-out callers cannot read a membership', opts, async () => {
  const t = await teacher();
  const child = await t.child('Ada');
  await db.subscription.create({
    data: { userId: t.userId, plan: 'yearly', startsAt: days(-1), endsAt: days(364) },
  });
  for (const role of ['student', 'guardian'] as const) {
    const actor = await account();
    await link(actor, child, role);
    await call(actor.token, 403, '/subscription');
  }
  // The same teacher as a guardian elsewhere sees no membership either.
  const elsewhere = await teacher();
  await link(t, await elsewhere.child('Ece'), 'guardian');
  await call(t.token, 403, '/subscription');
  await call(secret(), 401, '/subscription');
});

test('no client can write a membership', opts, async () => {
  const t = await teacher();
  await call(t.token, 404, '/subscription', { plan: 'yearly', endsAt: future });
  equal(await db.subscription.count({ where: { userId: t.userId } }), 0);
});

test('membership and lesson payments never change each other', opts, async () => {
  const t = await teacher();
  const child = await t.child('Ada');
  const day = new Date(Date.now() - 2 * 86400000).toISOString().slice(0, 10);
  const entry = (body: object) =>
    write(t.token, 201, '/finance/entries', { studentId: child.id, day, note: '', ...body });
  const payment = { kind: 'payment', amount: 4000, method: 'cash' };
  const balance = async () =>
    statement.parse(await call(t.token, 200, '/finance/students/' + child.id)).balance;
  const totals = async () => overview.parse(await call(t.token, 200, '/finance'));

  await entry({ kind: 'period', title: 'Aralık', amount: 10000 });
  await entry(payment);
  equal(await read(t), null, 'A lesson payment must not start a membership');
  const before = [await balance(), await totals()];
  equal(before[0], 6000);

  const where = { userId: t.userId };
  await db.subscription.create({
    data: { ...where, plan: 'monthly', startsAt: days(-30), endsAt: days(1) },
  });
  deepStrictEqual([await balance(), await totals()], before);
  await db.subscription.update({ where, data: { renews: false, endsAt: days(-1) } });
  deepStrictEqual([await balance(), await totals()], before);
  const ended = await read(t);
  await entry(payment);
  deepStrictEqual(await read(t), ended);
});
