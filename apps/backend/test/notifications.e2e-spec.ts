import { deepStrictEqual, equal, ok, rejects } from 'node:assert/strict';
import { randomUUID } from 'node:crypto';
import { afterEach, beforeEach, test } from 'node:test';
import { Role } from '@prisma/client';
import { createApp } from '../src/create-app';
import { Database } from '../src/auth/database';
import { digest, secret } from '../src/auth/session';
import { feed } from '../src/notifications/openapi';
import { dayStart, localDay } from '../src/lessons/rules';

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

const at = (minutes: number) => new Date(Date.now() + minutes * 60000).toISOString();
const defaults = {
  lessonLead: 15,
  homeworkLead: 1440,
  payments: true,
  requests: true,
  quietStart: 1320,
  quietEnd: 480,
};

async function setup() {
  const t = await teacher();
  const a = await t.child('Ada'),
    b = await t.child('Ece');
  const guardian = await account(),
    student = await account();
  const guardianLink = await link(guardian, a, 'guardian');
  await link(student, a, 'student');
  const see = async (actor: Actor) => feed.parse(await call(actor.token, 200, '/notifications'));
  const kinds = async (actor: Actor) => (await see(actor)).items.map((i) => i.kind).sort();
  const save = (actor: Actor, change: object, status = 201) =>
    call(actor.token, status, '/notifications/settings', { ...defaults, ...change });
  const lesson = async (target: object, minutes: number) =>
    (
      await write(t.token, 201, '/lessons', {
        startsAt: at(minutes),
        zone: 'Europe/Istanbul',
        minutes: 30,
        location: '',
        online: true,
        count: 1,
        intervalWeeks: 1,
        pricing: 'free',
        rate: 0,
        ...target,
      })
    ).id as string;
  const assign = (minutes: number, target: object = { studentId: a.id }) =>
    write(t.token, 201, '/classroom/assignments', {
      title: 'Türev testi',
      text: '',
      type: 'questions',
      dueAt: at(minutes),
      ...target,
    });
  return { t, a, b, guardian, guardianLink, student, see, kinds, save, lesson, assign };
}

test('DD10A a lesson reminder reaches only its own people', opts, async () => {
  const { t, a, b, guardian, student, see, lesson } = await setup();
  const near = await lesson({ studentId: a.id }, 10);
  const later = await lesson({ studentId: a.id }, 300);
  await lesson({ studentId: b.id }, 600);
  const other = await teacher();
  for (const actor of [guardian, student]) {
    const view = await see(actor);
    deepStrictEqual(
      view.items.map((i) => [i.kind, i.target, i.unread]),
      [['lesson', near, true]],
    );
    deepStrictEqual(view.reminders.map((r) => r.key), ['lesson/' + later]);
    equal(Date.parse(view.reminders[0].when) - Date.parse(view.reminders[0].at), 15 * 60000);
  }
  const mine = await see(t);
  equal(mine.reminders.length, 2);
  // A lock screen never shows the name of a student.
  ok(!JSON.stringify(mine.reminders).includes('Ada'));
  const foreign = await see(other);
  deepStrictEqual([foreign.items, foreign.reminders], [[], []]);
});

test('DD10A a turned off preference stops the news and the reminder', opts, async () => {
  const { t, a, guardian, student, see, save, lesson, assign } = await setup();
  await lesson({ studentId: a.id }, 10);
  await lesson({ studentId: a.id }, 300);
  await assign(600);
  equal((await see(student)).items.length, 3);
  await save(student, { lessonLead: null, homeworkLead: null });
  const off = await see(student);
  deepStrictEqual([off.items, off.reminders], [[], []]);
  equal(off.settings.lessonLead, null);
  // The choice belongs to one account in one role.
  equal((await see(guardian)).items.length, 3);
  deepStrictEqual((await see(t)).settings, defaults);
  await save(student, { lessonLead: 1440, homeworkLead: null });
  equal((await see(student)).items.filter((i) => i.kind === 'lesson').length, 2);
});

test('DD10A a cancelled lesson and a removed link leave nothing behind', opts, async () => {
  const { t, a, guardian, guardianLink, see, kinds, lesson } = await setup();
  const near = await lesson({ studentId: a.id }, 10);
  await lesson({ studentId: a.id }, 300);
  deepStrictEqual(await kinds(guardian), ['lesson']);
  await write(t.token, 201, '/lessons/' + near + '/transition', { version: 0, action: 'cancel', scope: 'one' });
  deepStrictEqual(await kinds(guardian), []);
  equal((await see(guardian)).reminders.length, 1);
  await db.invitation.update({ where: { id: guardianLink.id }, data: { revokedAt: new Date() } });
  equal((await see(guardian)).reminders.length, 0);
  await db.session.updateMany({ where: { userId: guardian.userId }, data: { membershipId: null, role: null } });
  await call(guardian.token, 403, '/notifications');
  await call(guardian.token, 403, '/notifications/settings', defaults);
});

test('DD10A each side of a lesson request hears what the other did', opts, async () => {
  const { t, a, guardian, student, kinds, see, save } = await setup();
  const ask = async (hours: number) =>
    (
      await write(student.token, 201, '/lessons/requests', {
        studentId: a.id,
        startsAt: at(hours * 60),
        minutes: 30,
        zone: 'Europe/Istanbul',
      })
    ).id as string;
  const answer = (actor: Actor, id: string, body: object) =>
    write(actor.token, 201, '/lessons/requests/' + id, body);
  const first = await ask(100);
  deepStrictEqual([await kinds(t), await kinds(student)], [['request'], []]);
  await answer(t, first, { action: 'propose', startsAt: at(6060), minutes: 30, zone: 'Europe/Istanbul' });
  deepStrictEqual([await kinds(t), await kinds(student)], [[], ['offer']]);
  await answer(student, first, { action: 'accept' });
  deepStrictEqual([await kinds(t), await kinds(student)], [['accepted'], []]);
  await answer(t, await ask(200), { action: 'reject' });
  deepStrictEqual(await kinds(student), ['rejected']);
  deepStrictEqual(await kinds(guardian), []);
  await save(t, { requests: false });
  equal((await see(t)).items.length, 0);
});

test('DD10A homework news follows the hand-in and the review', opts, async () => {
  const { t, a, b, guardian, student, kinds, see, assign } = await setup();
  await assign(600);
  deepStrictEqual(await kinds(student), ['assigned', 'due']);
  deepStrictEqual(await kinds(t), ['due']);
  const row = await db.recipient.findFirstOrThrow({ where: { studentId: a.id } });
  await write(student.token, 201, '/learning/homework/' + row.id, { version: 0, text: 'Bitti' });
  deepStrictEqual(await kinds(t), ['handedIn']);
  deepStrictEqual(await kinds(student), ['assigned']);
  const review = (version: number, body: object) =>
    write(t.token, 201, '/classroom/recipients/' + row.id, { version, ...body });
  await review(1, { status: 'revise', feedback: 'Tekrar bak' });
  deepStrictEqual(await kinds(guardian), ['assigned', 'due', 'reviewed']);
  ok(!JSON.stringify(await see(guardian)).includes('Tekrar bak'));
  const { id } = await write(t.token, 201, '/classroom/groups', { name: 'Sayısal', subject: 'Fen', students: [a.id, b.id] });
  await assign(3000, { groupId: id, groupVersion: 0 });
  // One planned reminder for the teacher, however many students are in the group.
  const [planned, ...others] = (await see(t)).reminders;
  equal(others.length, 0);
  // Its key stays the same while some students hand in and others do not.
  const first = await db.recipient.findFirstOrThrow({
    where: { assignment: { groupName: 'Sayısal' } },
    orderBy: { studentId: 'asc' },
  });
  await db.recipient.update({ where: { id: first.id }, data: { status: 'submitted' } });
  equal((await see(t)).reminders[0].key, planned.key);
});

test('DD10A only the teacher hears about an overdue debt', opts, async () => {
  const { t, a, b, guardian, student, kinds, see, save } = await setup();
  const debt = (studentId: string, days: number) =>
    write(t.token, 201, '/finance/entries', {
      studentId,
      kind: 'period',
      title: 'Aralık',
      amount: 5000,
      note: '',
      day: localDay(new Date(Date.now() - days * 86400000), 'Europe/Istanbul'),
    });
  await debt(a.id, 9);
  await debt(b.id, 6);
  const [item, ...rest] = (await see(t)).items;
  deepStrictEqual([item.kind, item.person, rest.length], ['overdue', 'Ada', 0]);
  deepStrictEqual([await kinds(guardian), await kinds(student)], [[], []]);
  equal(item.late, 2);
  // An older open debt does not hide the one that became overdue today.
  await debt(a.id, 30);
  await debt(a.id, 7);
  deepStrictEqual(
    (await see(t)).items.map((i) => [i.person, i.late]),
    [['Ada', 0], ['Ada', 2]],
  );
  // A payment settles the oldest debt first.
  const pay = (amount: number) =>
    write(t.token, 201, '/finance/entries', {
      studentId: a.id, kind: 'payment', method: 'cash', amount, note: '',
      day: localDay(new Date(), 'Europe/Istanbul'),
    });
  await pay(10000);
  deepStrictEqual((await see(t)).items.map((i) => i.late), [0]);
  await save(t, { payments: false });
  deepStrictEqual(await kinds(t), []);
});

test('DD10A reading marks only what was shown and settings are checked', opts, async () => {
  const { a, student, see, save, lesson } = await setup();
  await lesson({ studentId: a.id }, 10);
  const { now } = await see(student);
  const mark = (until: string, status = 201) => call(student.token, status, '/notifications/read', { until });
  await mark('2020-01-01T00:00:00.000Z');
  equal((await see(student)).items[0].unread, true);
  await Promise.all([mark(now), mark(now)]);
  equal((await see(student)).items[0].unread, false);
  // An older or a future answer does not move the mark.
  await mark('2020-01-01T00:00:00.000Z');
  await mark(future);
  equal((await see(student)).items[0].unread, false);
  const row = await db.alertSetting.findFirstOrThrow({ where: { userId: student.userId } });
  ok(+row.readAt! <= Date.now());
  // Saving preferences keeps the mark.
  await save(student, { quietStart: null, quietEnd: null });
  equal((await see(student)).items[0].unread, false);
  await save(student, { quietStart: 60, quietEnd: 60 }, 400);
  await save(student, { quietStart: null }, 400);
  await save(student, { lessonLead: 7 }, 400);
  await save(student, { extra: 1 }, 400);
  await rejects(db.alertSetting.update({
    where: { workspaceId_userId_role: { workspaceId: row.workspaceId, userId: row.userId, role: 'student' } },
    data: { quietStart: 60, quietEnd: null },
  }));
});

test('DD10A a day starts at local midnight', () => {
  equal(dayStart('2026-12-24', 'Europe/Istanbul').toISOString(), '2026-12-23T21:00:00.000Z');
  equal(dayStart('2026-03-29', 'Europe/Berlin').toISOString(), '2026-03-28T23:00:00.000Z');
  // Clocks that skip midnight start the day at 01:00.
  equal(dayStart('2026-03-08', 'America/Havana').toISOString(), '2026-03-08T05:00:00.000Z');
  equal(dayStart('2026-03-29', 'Asia/Beirut').toISOString(), '2026-03-28T22:00:00.000Z');
  equal(dayStart('2026-10-26', 'Europe/Berlin').toISOString(), '2026-10-25T23:00:00.000Z');
});
