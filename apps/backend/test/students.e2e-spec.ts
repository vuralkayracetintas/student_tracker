import { deepStrictEqual, equal, notEqual, ok } from 'node:assert/strict';
import { randomUUID } from 'node:crypto';
import { after, before, test } from 'node:test';
import { createApp } from '../src/create-app';
import { Database } from '../src/auth/database';
import { digest, secret } from '../src/auth/session';
import { searchKey } from '../src/students/contracts';

const url = process.env.DD_TEST_DATABASE_URL;
const opts = { skip: !url && 'Set DD_TEST_DATABASE_URL for isolated PostgreSQL tests' };
let app: Awaited<ReturnType<typeof createApp>>;
let db: Database;
let base: string;
before(async () => {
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
  base = (await app.getUrl()) + '/api/v1/students';
});
after(async () => { await app?.close(); });

async function teacher() {
  const token = secret();
  const user = await db.user.create({ data: { email: randomUUID() + '@example.test', passwordHash: 'unused' } });
  const workspace = await db.workspace.create({
    data: {
      name: 'Test', ownerId: user.id,
      memberships: { create: { userId: user.id, roles: { create: { role: 'teacher' } } } },
    },
    include: { memberships: true },
  });
  const membershipId = workspace.memberships[0].id;
  const key = { digest: digest(token) };
  await db.session.create({ data: { ...key, userId: user.id, membershipId, role: 'teacher' } });
  return { token, userId: user.id, workspaceId: workspace.id, key, membershipId };
}

async function request(token: string, status: number, path = '', data?: object) {
  const res = await fetch(base + path, {
    method: data ? 'POST' : 'GET',
    headers: { 'content-type': 'application/json', authorization: 'Bearer ' + token },
    body: data && JSON.stringify(data),
  });
  equal(res.status, status);
  equal(res.headers.get('cache-control'), 'no-store');
  return res.json() as Promise<any>;
}

const input = { fullName: 'Işık İpek', subject: 'Fizik' };

test('independent teachers, Turkish search, reopen, duplicate names and retry', opts, async () => {
  const a = await teacher(), b = await teacher();
  const data = { ...input, grade: '11', goal: 'Optik', requestId: secret(16) };
  const [first, retry] = await Promise.all([1, 2].map(() => request(a.token, 201, '', data)));
  deepStrictEqual(first, retry);
  deepStrictEqual(first, { id: first.id, ...input, grade: '11', goal: 'Optik', pricing: 'free', rate: 0 });
  await request(a.token, 409, '', { ...data, goal: 'Farklı' });
  deepStrictEqual(await request(a.token, 200, '/' + first.id), first);
  const hidden = await request(b.token, 404, '/' + first.id);
  deepStrictEqual(hidden, await request(b.token, 404, '/' + randomUUID()));
  equal((await request(b.token, 200)).total, 0);
  equal((await request(b.token, 200, '?q=ipek')).total, 0);
  const duplicate = await request(a.token, 201, '', input);
  notEqual(duplicate.id, first.id);
  equal(duplicate.grade, null);
  equal(duplicate.goal, null);
  notEqual((await request(b.token, 201, '', data)).id, first.id);
  const page = await request(a.token, 200, '?q=' + encodeURIComponent('IŞIK ipek'));
  equal(page.total, 2);
  deepStrictEqual(Object.keys(page.items[0]).sort(), ['fullName', 'grade', 'id', 'pricing', 'rate', 'subject']);
  for (const q of ['%25', '_', 'zzz']) equal((await request(a.token, 200, '?q=' + q)).total, 0);
  await request(a.token, 400, '?page=0');
  await request(a.token, 400, '?workspaceId=' + b.workspaceId);
  await request(a.token, 400, '', { ...data, workspaceId: b.workspaceId });
  await request(a.token, 400, '', { ...input, subject: ' ' });
  await request(a.token, 400, '/invalid');
  await db.student.createMany({
    data: Array.from({ length: 19 }, () => ({
      ...input, requestId: secret(16), workspaceId: a.workspaceId, searchName: searchKey(input.fullName),
    })),
  });
  const firstPage = await request(a.token, 200);
  const second = await request(a.token, 200, '?page=2');
  equal(firstPage.items.length, 20);
  equal(second.items.length, 1);
  equal(new Set([...firstPage.items, ...second.items].map(row => row.id)).size, 21);
  equal((await request(b.token, 200)).total, 1);
});

test('ASCII and decomposed Turkish searches preserve names and distinct profiles', opts, async () => {
  const a = await teacher();
  for (const fullName of ['Iris', 'Ilgın', 'İpek', 'Şule', 'Sule', 'Çağrı Öztürk']) {
    await request(a.token, 201, '', { ...input, fullName });
  }
  for (const [q, expected] of [
    ['iris', ['Iris']], ['ılgın', ['Ilgın']], ['ilgin', ['Ilgın']],
    ['ipek', ['İpek']], ['IPEK', ['İpek']], ['İpek'.normalize('NFD'), ['İpek']],
    ['sule', ['Sule', 'Şule']], ['ŞULE', ['Sule', 'Şule']],
    ['Şule'.normalize('NFD'), ['Sule', 'Şule']], ['cagri ozturk', ['Çağrı Öztürk']],
  ] as const) {
    const page = await request(a.token, 200, '?q=' + encodeURIComponent(q));
    deepStrictEqual(page.items.map((row: { fullName: string }) => row.fullName).sort(), expected, q);
  }
});

test('percent, underscore and backslash match only literal characters', opts, async () => {
  const a = await teacher();
  const literal = await request(a.token, 201, '', { ...input, fullName: 'A_B %50 \\x' });
  await request(a.token, 201, '', { ...input, fullName: 'AxB 50 x' });
  for (const q of ['_', '%50', '\\', 'A%B']) {
    const page = await request(a.token, 200, '?q=' + encodeURIComponent(q));
    deepStrictEqual(page.items.map((row: { id: string }) => row.id), q === 'A%B' ? [] : [literal.id], q);
  }
});

test('each operation requires a live session, active owner membership and teacher selection', opts, async () => {
  const a = await teacher(), b = await teacher();
  const { id } = await request(a.token, 201, '', input);
  async function denied(token: string, status: number) {
    await request(token, status);
    await request(token, status, '/' + id);
    await request(token, status, '', input);
  }
  await denied('', 401);
  await db.user.update({ where: { id: a.userId }, data: { active: false } });
  await denied(a.token, 401);
  await db.user.update({ where: { id: a.userId }, data: { active: true } });
  await db.session.update({ where: a.key, data: { membershipId: null, role: null } });
  await denied(a.token, 403);
  const guest = await db.membership.create({
    data: { userId: a.userId, workspaceId: b.workspaceId,
      roles: { create: [{ role: 'student' }, { role: 'guardian' }, { role: 'teacher' }] } },
  });
  for (const role of ['student', 'guardian', 'teacher'] as const) {
    await db.session.update({ where: a.key, data: { membershipId: guest.id, role } });
    await denied(a.token, 403);
  }
  await db.session.update({ where: a.key, data: { membershipId: b.membershipId, role: 'teacher' } });
  await denied(a.token, 403);
  await db.session.update({ where: a.key, data: { membershipId: a.membershipId } });
  await db.membership.update({ where: { id: a.membershipId }, data: { active: false } });
  await denied(a.token, 403);
  await db.membership.update({ where: { id: a.membershipId }, data: { active: true } });
  await db.workspace.update({ where: { id: a.workspaceId }, data: { active: false } });
  await denied(a.token, 403);
  await db.session.update({ where: a.key, data: { revokedAt: new Date() } });
  await denied(a.token, 401);
  equal(await db.student.count({ where: { workspaceId: a.workspaceId } }), 1);
  ok(!(await db.student.count({ where: { workspaceId: b.workspaceId } })));
});
