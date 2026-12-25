import { deepStrictEqual, equal, ok } from 'node:assert/strict';
import { randomUUID } from 'node:crypto';
import { afterEach, beforeEach, test } from 'node:test';
import { Role } from '@prisma/client';
import { createApp } from '../src/create-app';
import { Database } from '../src/auth/database';
import { digest, secret } from '../src/auth/session';
import { agenda } from '../src/agenda/openapi';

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

async function setup() {
  const t = await teacher();
  const a = await t.child('Ada'),
    b = await t.child('Ece');
  const guardian = await account(),
    student = await account();
  const guardianLink = await link(guardian, a, 'guardian');
  await link(student, a, 'student');
  const see = async (actor: Actor) => agenda.parse(await call(actor.token, 200, '/agenda'));
  const lesson = async (target: object, minutes: number) =>
    (
      await write(t.token, 201, '/lessons', {
        startsAt: at(minutes),
        zone: 'Europe/Istanbul',
        minutes: 30,
        location: 'Gizli Sokak 5',
        online: false,
        count: 1,
        intervalWeeks: 1,
        pricing: 'fixed',
        rate: 98765,
        ...target,
      })
    ).id as string;
  return { t, a, b, guardian, guardianLink, student, see, lesson };
}

test('DD10I the agenda holds only the own lessons, without place and price', opts, async () => {
  const { t, a, b, guardian, student, see, lesson } = await setup();
  const mine = await lesson({ studentId: a.id }, 60);
  const other = await lesson({ studentId: b.id }, 120);
  await lesson({ studentId: a.id }, 61 * 1440);
  deepStrictEqual(
    (await see(t)).lessons.map((l) => [l.id, l.person, l.title, l.done]),
    [
      [mine, 'Ada', 'Fen', false],
      [other, 'Ece', 'Fen', false],
    ],
  );
  for (const actor of [guardian, student]) {
    deepStrictEqual((await see(actor)).lessons.map((l) => l.id), [mine]);
  }
  const text = JSON.stringify(await call(t.token, 200, '/agenda'));
  ok(!/Gizli|98765|hedef/.test(text));
  deepStrictEqual(await see(await teacher()), { lessons: [], tasks: [] });
  await call(secret(), 401, '/agenda');
});

test('DD10I a cancelled lesson and a removed link leave the agenda', opts, async () => {
  const { t, a, b, guardian, guardianLink, see, lesson } = await setup();
  const first = await lesson({ studentId: a.id }, 60);
  const kept = await lesson({ studentId: a.id }, 120);
  const cancel = { version: 0, action: 'cancel', scope: 'one' };
  await write(t.token, 201, '/lessons/' + first + '/transition', cancel);
  deepStrictEqual((await see(guardian)).lessons.map((l) => l.id), [kept]);
  // A second child keeps the role of the guardian after the first link is gone.
  await link(guardian, b, 'guardian');
  await db.invitation.update({ where: { id: guardianLink.id }, data: { revokedAt: new Date() } });
  deepStrictEqual((await see(guardian)).lessons, []);
});

test('DD10I a group lesson appears once for the teacher and under the own name for a guardian', opts, async () => {
  const { t, a, b, guardian, see, lesson } = await setup();
  const group = await write(t.token, 201, '/classroom/groups', {
    name: 'Hafta sonu',
    subject: 'Fizik',
    students: [a.id, b.id],
  });
  await lesson({ groupId: group.id, groupVersion: 0 }, 60);
  deepStrictEqual((await see(t)).lessons.map((l) => [l.person, l.title]), [['Hafta sonu', 'Fizik']]);
  deepStrictEqual((await see(guardian)).lessons.map((l) => [l.person, l.title]), [['Ada', 'Fizik']]);
});

test('DD10I homework is open for the family first and waits for the teacher after it', opts, async () => {
  const { t, a, b, guardian, student, see } = await setup();
  const assign = (studentId: string, title: string) =>
    write(t.token, 201, '/classroom/assignments', {
      title,
      text: '',
      type: 'questions',
      dueAt: at(600),
      studentId,
    });
  await assign(a.id, 'Türev testi');
  await assign(b.id, 'Başka ödev');
  for (const actor of [guardian, student]) {
    deepStrictEqual((await see(actor)).tasks.map((x) => [x.title, x.person]), [['Türev testi', 'Ada']]);
  }
  deepStrictEqual((await see(t)).tasks, []);
  await db.recipient.updateMany({ where: { studentId: a.id }, data: { status: 'submitted' } });
  deepStrictEqual((await see(student)).tasks, []);
  equal((await see(t)).tasks[0].title, 'Türev testi');
});
