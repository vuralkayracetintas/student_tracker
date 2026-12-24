import { deepStrictEqual, equal, ok, rejects } from 'node:assert/strict';
import { randomUUID } from 'node:crypto';
import { afterEach, beforeEach, test } from 'node:test';
import { Role } from '@prisma/client';
import { createApp } from '../src/create-app';
import { Database } from '../src/auth/database';
import { digest, secret } from '../src/auth/session';
import { overview, statement } from '../src/finance/openapi';
import { localDay } from '../src/lessons/rules';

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

const ago = (days: number) => new Date(Date.now() - days * 86400000);
const day = (days: number) => localDay(ago(days), 'Europe/Istanbul');

async function setup() {
  const t = await teacher();
  const a = await t.child('Ada'),
    b = await t.child('Ece');
  const guardian = await account(),
    student = await account();
  await link(guardian, a, 'guardian');
  await link(student, a, 'student');
  const see = async (actor: Actor, id = a.id) =>
    statement.parse(await call(actor.token, 200, '/finance/students/' + id)) as any;
  const add = (status: number, body: object, actor: Actor = t) =>
    write(actor.token, status, '/finance/entries', {
      studentId: a.id,
      day: day(0),
      note: '',
      ...((body as any).kind === 'payment' && { method: 'cash' }),
      ...body,
    });
  const lesson = async (studentId: string, days: number, price: object) => {
    const { id } = await write(t.token, 201, '/lessons', {
      studentId,
      startsAt: ago(days).toISOString(),
      zone: 'Europe/Istanbul',
      minutes: 60,
      location: '',
      online: true,
      count: 1,
      intervalWeeks: 1,
      ...price,
    });
    return id as string;
  };
  const complete = (id: string, status = 201) =>
    write(t.token, status, '/lessons/' + id + '/complete', {
      version: 0,
      seconds: 3600,
      attended: true,
      topic: 'Kuvvet',
      evaluation: '',
      goal: '',
    });
  return { t, a, b, guardian, student, see, add, lesson, complete };
}

test('DD09 a payment of 40 against a debt of 100 leaves 60', opts, async () => {
  const { t, a, see, add, lesson, complete } = await setup();
  await complete(await lesson(a.id, 1, { pricing: 'fixed', rate: 10000 }));
  const body = { key: randomUUID(), kind: 'payment', amount: 4000, note: 'Elden' };
  await Promise.all([add(201, body), add(201, body)]);
  await add(409, { ...body, amount: 5000 });
  const view = await see(t);
  deepStrictEqual([view.balance, view.overdue], [6000, 0]);
  equal(view.lines.length, 2);
  const board = overview.parse(await call(t.token, 200, '/finance')) as any;
  equal(board.students.find((s: any) => s.id === a.id).balance, 6000);
  equal(board.months.reduce((sum: number, m: any) => sum + m.collected, 0), 4000);
  equal(board.months.flatMap((m: any) => m.weeks).reduce((sum: number, w: number) => sum + w, 0), 4000);
  equal(view.lines.find((l: any) => l.kind === 'lesson').title, 'Kuvvet');
  equal(view.lines.find((l: any) => l.kind === 'payment').method, 'cash');
  equal(board.months.reduce((sum: number, m: any) => sum + m.charged, 0), 10000);
  // Paying more than the debt is kept as an advance.
  await add(201, { kind: 'payment', amount: 7000 });
  equal((await see(t)).balance, -1000);
});

test('DD09 a package is a debt once and one lesson uses one credit', opts, async () => {
  const { t, a, see, add, lesson, complete } = await setup();
  const sale = { key: randomUUID(), kind: 'package', amount: 50000, credits: 2 };
  const [{ id }] = await Promise.all([add(201, sale), add(201, sale)]);
  deepStrictEqual([(await see(t)).balance, (await see(t)).credits], [50000, 2]);
  const first = await lesson(a.id, 3, { pricing: 'package', rate: 0 });
  const done = {
    version: 0, seconds: 3600, attended: true, topic: 'Kuvvet', evaluation: '', goal: '',
  };
  const statuses = await Promise.all(
    [1, 2].map(() =>
      fetch(base + '/lessons/' + first + '/complete', {
        method: 'POST',
        headers: { 'content-type': 'application/json', authorization: 'Bearer ' + t.token },
        body: JSON.stringify({ key: randomUUID(), ...done }),
      }).then((r) => r.status),
    ),
  );
  deepStrictEqual(statuses.sort(), [201, 409]);
  let view = await see(t);
  deepStrictEqual([view.balance, view.credits], [50000, 1]);
  deepStrictEqual(view.lines.map((l: any) => [l.kind, l.amount, l.credits]), [
    ['package', 50000, 2],
    ['lesson', 0, -1],
  ]);
  // A used package cannot be voided.
  const reason = { reason: 'Yanlış öğrenci' };
  equal((await write(t.token, 409, '/finance/entries/' + id + '/void', reason)).code, 'PACKAGE_EMPTY');
  equal((await see(t)).balance, 50000);
  await complete(await lesson(a.id, 2, { pricing: 'package', rate: 0 }));
  equal((await complete(await lesson(a.id, 1, { pricing: 'package', rate: 0 }), 409)).code, 'PACKAGE_EMPTY');
  view = await see(t);
  deepStrictEqual([view.balance, view.credits], [50000, 0]);
});

test('DD09 a debt is overdue on the seventh day and payments settle the oldest first', opts, async () => {
  const { t, see, add } = await setup();
  await add(201, { kind: 'period', title: 'Eylül', amount: 30000, day: day(30) });
  await add(201, { kind: 'period', title: 'Ekim', amount: 20000, day: day(7) });
  await add(201, { kind: 'period', title: 'Kasım', amount: 10000, day: day(6) });
  deepStrictEqual([(await see(t)).balance, (await see(t)).overdue], [60000, 50000]);
  equal((await see(t)).due, day(23));
  await add(201, { kind: 'payment', amount: 35000 });
  deepStrictEqual([(await see(t)).balance, (await see(t)).overdue], [25000, 15000]);
  equal((await see(t)).due, day(0));
  const { id } = await add(201, { kind: 'payment', amount: 25000 });
  deepStrictEqual([(await see(t)).balance, (await see(t)).overdue], [0, 0]);
  equal((await see(t)).due, null);
  const cancel = { key: randomUUID(), reason: 'Çift yazıldı' };
  const path = '/finance/entries/' + id + '/void';
  await Promise.all([cancel, cancel].map((x) => call(t.token, 201, path, x)));
  await write(t.token, 409, path, { reason: 'Yeniden' });
  const view = await see(t);
  equal(view.balance, 25000);
  const gone = view.lines.find((l: any) => l.id === id);
  deepStrictEqual([gone.voided, gone.reason], [true, 'Çift yazıldı']);
});

test('DD09 a guardian reads one child without notes and nobody else reaches finance', opts, async () => {
  const { t, a, b, guardian, student, see, add } = await setup();
  await add(201, { kind: 'payment', amount: 100, note: 'Gizli tahsilat notu' });
  const wrong = await add(201, { kind: 'period', title: 'Hatalı', amount: 200 });
  await write(t.token, 201, '/finance/entries/' + wrong.id + '/void', { reason: 'Gizli gerekçe' });
  await add(201, { studentId: b.id, kind: 'period', title: 'Ece borcu', amount: 300 });
  const view = await see(guardian);
  deepStrictEqual(view.lines.map((l: any) => l.kind), ['payment']);
  equal(view.price, undefined);
  ok(!/Gizli|Hatalı|Ece|note|reason|rate|method/.test(JSON.stringify(view)));
  await call(guardian.token, 404, '/finance/students/' + b.id);
  const other = await teacher();
  await call(other.token, 404, '/finance/students/' + a.id);
  const entry = { kind: 'payment', amount: 100 };
  await add(404, entry, other);
  await write(other.token, 404, '/finance/entries/' + wrong.id + '/void', { reason: 'x' });
  await write(other.token, 404, '/finance/students/' + a.id + '/price', { pricing: 'free', rate: 0 });
  for (const actor of [guardian, student]) {
    await call(actor.token, 403, '/finance');
    await add(403, entry, actor);
    await write(actor.token, 403, '/finance/entries/' + wrong.id + '/void', { reason: 'x' });
    await write(actor.token, 403, '/finance/students/' + a.id + '/price', { pricing: 'free', rate: 0 });
  }
  await call(student.token, 403, '/finance/students/' + a.id);
  // Learning views still carry no finance data.
  for (const actor of [guardian, student]) {
    const body = JSON.stringify(await call(actor.token, 200, '/learning/students/' + a.id));
    ok(!/balance|credits|amount|pricing/.test(body));
  }
  await db.invitation.updateMany({ where: { acceptedById: guardian.userId }, data: { revokedAt: new Date() } });
  await call(guardian.token, 404, '/finance/students/' + a.id);
});

test('DD09 values are validated and a suggested price never changes old lessons', opts, async () => {
  const { t, a, see, add, lesson } = await setup();
  await add(400, { kind: 'payment', amount: 0 });
  await add(400, { kind: 'payment', amount: 10.5 });
  await add(400, { kind: 'payment', amount: 100, method: 'crypto' });
  await add(400, { kind: 'period', title: 'Ocak', amount: 100, method: 'cash' });
  await add(400, { kind: 'payment', amount: 100, day: day(-3) });
  await add(400, { kind: 'payment', amount: 100, credits: 1 });
  await add(400, { kind: 'period', title: ' ', amount: 100 });
  await add(400, { kind: 'package', credits: 0, amount: 100 });
  const planned = await lesson(a.id, 1, { pricing: 'fixed', rate: 10000 });
  const path = '/finance/students/' + a.id + '/price';
  await write(t.token, 400, path, { pricing: 'fixed', rate: 0 });
  await write(t.token, 201, path, { pricing: 'hourly', rate: 45000 });
  deepStrictEqual((await see(t)).price, { pricing: 'hourly', rate: 45000 });
  const { items } = await call(t.token, 200, '/students');
  deepStrictEqual(items.filter((s: any) => s.id === a.id).map((s: any) => [s.pricing, s.rate]), [['hourly', 45000]]);
  equal((await call(t.token, 200, '/lessons/' + planned)).rate, 10000);
  await rejects(db.ledgerEntry.create({
    data: { workspaceId: t.areaId, studentId: a.id, kind: 'payment', day: new Date(), title: '', note: '', amount: -1, method: 'cash' },
  }));
  // The day is judged in the time zone of the teaching area, at any hour.
  const zone = (name: string) =>
    db.availability.upsert({
      where: { workspaceId: t.areaId },
      create: { workspaceId: t.areaId, zone: name, weekdays: [1], start: 540, end: 600, gap: 0 },
      update: { zone: name },
    });
  const west = 'Pacific/Pago_Pago',
    east = 'Pacific/Kiritimati';
  await zone(west);
  await add(400, { kind: 'payment', amount: 100, day: localDay(ago(-1), west) });
  await add(201, { kind: 'payment', amount: 100, day: localDay(ago(0), west) });
  await zone(east);
  await add(201, { kind: 'payment', amount: 100, day: localDay(ago(0), east) });
});

test('DD09 lessons left follow the order of recording, not the lesson day', opts, async () => {
  const { t, a, see, add, lesson, complete } = await setup();
  const moves = async () =>
    (await see(t)).lines.filter((l: any) => l.credits && !l.voided).map((l: any) => [l.kind, l.left]);
  const first = await add(201, { kind: 'package', amount: 100, credits: 1 });
  // An older lesson and one of today are taken from packages sold today.
  await complete(await lesson(a.id, 3, { pricing: 'package', rate: 0 }));
  await add(201, { kind: 'package', amount: 300, credits: 2 });
  await complete(await lesson(a.id, 1, { pricing: 'package', rate: 0 }));
  deepStrictEqual(await moves(), [['package', 2], ['package', 1], ['lesson', 1], ['lesson', 0]]);
  // The voided package had made the first lesson possible.
  await write(t.token, 201, '/finance/entries/' + first.id + '/void', { reason: 'Yanlış' });
  equal((await see(t)).credits, 0);
  deepStrictEqual(await moves(), [['package', 2], ['lesson', 1], ['lesson', 0]]);
});

test('DD09 correcting a lesson keeps its place among package movements', opts, async () => {
  const { t, a, see, add, lesson, complete } = await setup();
  const left = async (id: string) => (await see(t)).lines.find((l: any) => l.id === id)?.left;
  await add(201, { kind: 'package', amount: 800, credits: 8 });
  const first = await lesson(a.id, 2, { pricing: 'package', rate: 0 });
  const second = await lesson(a.id, 1, { pricing: 'package', rate: 0 });
  await complete(first);
  await complete(second);
  const correct = async (topic: string, attended = true) => {
    const { version } = await call(t.token, 200, '/lessons/' + first);
    await write(t.token, 201, '/lessons/' + first + '/correct', {
      version, seconds: 3600, attended, topic, evaluation: '', goal: '', reason: 'Düzeltme',
    });
  };
  await correct('Hareket');
  await correct('Enerji');
  equal((await see(t)).lines.find((l: any) => l.id === first).title, 'Enerji');
  deepStrictEqual([await left(first), await left(second)], [7, 6]);
  // Given back and taken again, it now counts from the second time.
  await correct('Enerji', false);
  deepStrictEqual([await left(first), await left(second)], [undefined, 7]);
  await correct('Enerji');
  deepStrictEqual([await left(first), await left(second), (await see(t)).credits], [6, 7, 6]);
});
