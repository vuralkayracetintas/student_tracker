import { deepStrictEqual, equal } from 'node:assert/strict';
import { randomUUID } from 'node:crypto';
import { afterEach, beforeEach, test } from 'node:test';
import { Role } from '@prisma/client';
import { createApp } from '../src/create-app';
import { Database } from '../src/auth/database';
import { digest, secret } from '../src/auth/session';
import { conversation, threads } from '../src/messages/openapi';
import { feed } from '../src/notifications/openapi';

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

const image = Buffer.from('ffd8ff00', 'hex').toString('base64');

/** A teacher with one student whose own account and guardian are both linked. */
async function scene() {
  const t = await teacher();
  const child = await t.child('Ada');
  const student = await account(),
    guardian = await account();
  const s = await link(student, child, 'student');
  const g = await link(guardian, child, 'guardian');
  return { t, child, student, guardian, s: '/messages/' + s.id, g: '/messages/' + g.id };
}

const list = async (actor: Actor) => threads.parse(await call(actor.token, 200, '/messages')).threads;
const read = async (actor: Actor, path: string) => conversation.parse(await call(actor.token, 200, path));
const texts = async (actor: Actor, path: string) => (await read(actor, path)).items.map((m) => m.text);
const send = async (actor: Actor, path: string, text: string, extra = {}) =>
  (await write(actor.token, 201, path, { text, ...extra })).id as string;
const news = async (actor: Actor) =>
  feed.parse(await call(actor.token, 200, '/notifications')).items.filter((i) => i.kind === 'message');

test('both sides of a link can write and each sees its own side', opts, async () => {
  const { t, student, s } = await scene();
  await send(student, s, ' 7. soruya bakabilir miyiz? ');
  await send(t, s, 'Tabii');
  const mine = (await read(student, s)).items.map((m) => [m.text, m.mine]);
  deepStrictEqual(mine, [
    ['7. soruya bakabilir miyiz?', true],
    ['Tabii', false],
  ]);
  deepStrictEqual(
    (await read(t, s)).items.map((m) => m.mine),
    [false, true],
  );
  equal((await read(t, s)).thread.email, 'linked@example.test');
  equal((await read(student, s)).thread.email, undefined);
});

test('nobody outside the two participants reads or writes', opts, async () => {
  const { t, child, student, guardian, s, g } = await scene();
  const m = await send(student, s, 'Yalnız öğretmene', { image });
  const other = await teacher();
  const stranger = await account();
  await link(stranger, await t.child('Ece'), 'student');
  const second = await account();
  await link(second, child, 'guardian');
  // The guardian of the same child does not read the child's conversation.
  for (const outsider of [guardian, second, other, stranger]) {
    await call(outsider.token, 404, s);
    await call(outsider.token, 404, s + '/' + m + '/image');
    await write(outsider.token, 404, s, { text: 'Ben de' });
    await call(outsider.token, 404, s + '/seen', { until: m });
    await call(outsider.token, 404, s + '/' + m + '/withdraw', {});
    const seen = JSON.stringify([
      await call(outsider.token, 200, '/messages'),
      await call(outsider.token, 200, '/notifications'),
    ]);
    equal(seen.includes('Yalnız öğretmene') || seen.includes(s.slice(10)), false);
  }
  await call(student.token, 404, g);
  await call(secret(), 401, '/messages');
  await call(secret(), 401, s);
  // An id of another conversation opens nothing through an own one.
  await call(guardian.token, 404, g + '/' + m + '/image');
  await call(guardian.token, 404, g + '?before=' + m);
  await call(guardian.token, 404, g + '/seen', { until: m });
  deepStrictEqual(await texts(t, s), ['Yalnız öğretmene']);
  deepStrictEqual(await texts(t, g), []);
});

test('a removed link closes the conversation and a new one starts empty', opts, async () => {
  const { t, child, student, s } = await scene();
  const body = { key: randomUUID(), text: 'Eski' };
  await call(student.token, 201, s, body);
  const answer = { key: randomUUID(), text: 'Yanıt' };
  const sent = await call(t.token, 201, s, answer);
  equal((await call(t.token, 201, s, answer)).id, sent.id);
  const id = s.slice(10);
  const res = await fetch(base + '/students/' + child.id + '/invitations/' + id + '/revoke', {
    method: 'POST',
    headers: { 'content-type': 'application/json', authorization: 'Bearer ' + t.token },
    body: JSON.stringify({ linked: true }),
  });
  equal(res.status, 204);
  await call(student.token, 403, s);
  const next = await account();
  const fresh = '/messages/' + (await link(next, child, 'student')).id;
  deepStrictEqual(await texts(next, fresh), []);
  await call(next.token, 404, s);
  await call(t.token, 404, s);
  equal((await list(t)).some((row) => row.id === id), false);
  await join(student, child.workspaceId, 'student');
  await call(student.token, 404, s);
  // Not even the receipt of an earlier message answers.
  await call(student.token, 404, s, body);
  await call(t.token, 404, s, answer);
  equal(await db.message.count({ where: { invitationId: id } }), 2);
});

test('the list shows the newest conversation, unread counts and no foreign text', opts, async () => {
  const { t, student, guardian, s, g } = await scene();
  deepStrictEqual(
    (await list(t)).map((row) => [row.last, row.unread]),
    [
      [null, 0],
      [null, 0],
    ],
  );
  await send(guardian, g, 'Teşekkürler');
  await send(student, s, 'Bir');
  const last = await send(student, s, 'İki');
  const rows = await list(t);
  deepStrictEqual(
    rows.map((row) => [row.role, row.last?.text, row.unread]),
    [
      ['student', 'İki', 2],
      ['guardian', 'Teşekkürler', 1],
    ],
  );
  deepStrictEqual(
    (await list(student)).map((row) => [row.id, row.last?.text, row.unread]),
    [[s.slice(10), 'İki', 0]],
  );
  const first = (await read(t, s)).items[0].id;
  await call(t.token, 201, s + '/seen', { until: last });
  equal((await list(t))[0].unread, 0);
  await call(t.token, 201, s + '/seen', { until: first });
  equal((await list(t))[0].unread, 0, 'An older mark changes nothing');
  await send(t, s, 'Yanıt');
  equal((await list(student))[0].unread, 1);
});

test('taking a message back erases it for both sides', opts, async () => {
  const { t, student, s } = await scene();
  const m = await send(student, s, 'Yanlış kişi', { image });
  equal((await call(t.token, 200, s + '/' + m + '/image')).image, image);
  await call(t.token, 404, s + '/' + m + '/withdraw', {});
  await call(student.token, 201, s + '/' + m + '/withdraw', {});
  await call(student.token, 201, s + '/' + m + '/withdraw', {});
  for (const reader of [t, student]) {
    const [row] = (await read(reader, s)).items;
    deepStrictEqual([row.text, row.hasImage, row.withdrawn], ['', false, true]);
    await call(reader.token, 404, s + '/' + m + '/image');
  }
  const stored = await db.message.findUniqueOrThrow({ where: { id: m } });
  deepStrictEqual([stored.text, stored.image], ['', null]);
  equal((await list(t))[0].unread, 0, 'Nothing is left to read');
  deepStrictEqual(await news(t), []);
});

test('a repeated send stores one message, a different one needs a new key', opts, async () => {
  const { t, student, s } = await scene();
  const body = { key: randomUUID(), text: 'Bir kez' };
  const [a, b] = await Promise.all([call(student.token, 201, s, body), call(student.token, 201, s, body)]);
  equal(a.id, b.id);
  await call(student.token, 409, s, { ...body, text: 'Başka' });
  deepStrictEqual(await texts(t, s), ['Bir kez']);
  await write(student.token, 400, s, { text: '  ' });
  await write(student.token, 400, s, { text: 'a'.repeat(1001) });
  await write(student.token, 400, s, { text: '', image: Buffer.from('metin').toString('base64') });
  await send(student, s, '', { image });
  equal((await read(t, s)).items[1].hasImage, true);
});

test('older messages come in pages without a gap', opts, async () => {
  const { t, s } = await scene();
  await db.message.createMany({
    data: Array.from({ length: 120 }, (_, i) => ({
      invitationId: s.slice(10),
      fromTeacher: i % 2 === 0,
      text: String(i),
    })),
  });
  const all: string[] = [];
  let page = await read(t, s);
  for (;;) {
    all.unshift(...page.items.map((m) => m.text));
    if (!page.more) break;
    page = await read(t, s + '?before=' + page.items[0].id);
  }
  deepStrictEqual(
    all,
    Array.from({ length: 120 }, (_, i) => String(i)),
  );
});

test('an unread conversation is one piece of news without its text', opts, async () => {
  const { t, student, guardian, s, g } = await scene();
  await send(student, s, 'Gizli bir');
  const last = await send(student, s, 'Gizli iki');
  await send(guardian, g, 'Merhaba');
  const items = await news(t);
  deepStrictEqual(items.map((i) => i.target).sort(), [s.slice(10), g.slice(10)].sort());
  equal(JSON.stringify(items).includes('Gizli'), false);
  deepStrictEqual(await news(student), [], 'Own messages are no news');
  await call(t.token, 201, s + '/seen', { until: last });
  deepStrictEqual(
    (await news(t)).map((i) => i.target),
    [g.slice(10)],
  );
  await send(t, s, 'Yanıt');
  deepStrictEqual(
    (await news(student)).map((i) => [i.person, i.title]),
    [['Ada', 'Test']],
  );
});
