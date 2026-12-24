import { deepStrictEqual, equal } from 'node:assert/strict';
import { randomUUID } from 'node:crypto';
import { afterEach, beforeEach, test } from 'node:test';
import { LessonStatus, Role } from '@prisma/client';
import { createApp } from '../src/create-app';
import { Database } from '../src/auth/database';
import { digest, secret } from '../src/auth/session';
import { summary } from '../src/summaries/openapi';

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
const plus = (actor: Actor, endsAt = days(30)) =>
  db.subscription.create({
    data: { userId: actor.userId, plan: 'monthly', startsAt: days(-60), endsAt },
  });

async function lesson(student: { id: string; workspaceId: string }, status: LessonStatus = 'completed') {
  const row = await db.lesson.create({
    data: {
      workspaceId: student.workspaceId,
      studentId: student.id,
      startsAt: days(-2),
      endsAt: days(-1.9),
      zone: 'Europe/Istanbul',
      location: '',
      online: true,
      pricing: 'free',
      rate: 0,
      status,
      version: 1,
    },
  });
  if (status === 'completed') {
    await db.lessonRevision.create({
      data: {
        lessonId: row.id,
        version: 1,
        attended: true,
        billable: true,
        seconds: 3600,
        topic: 'Türev',
        evaluation: 'Ders sonu değerlendirmesi',
        goal: 'Sonraki hedef',
        amount: 0,
        credits: 0,
        reverseAmount: 0,
        reverseCredits: 0,
      },
    });
  }
  return { id: row.id, path: '/lessons/' + row.id, summary: '/lessons/' + row.id + '/summary' };
}

const read = async (actor: Actor, path: string) => summary.parse(await call(actor.token, 200, path));
const text = { evaluation: 'İç türevde pratik gerekiyor.', practice: '20 soru' };

/** A teacher with Plus, one completed lesson and both linked readers. */
async function scene() {
  const t = await teacher();
  await plus(t);
  const child = await t.child('Ada');
  const student = await account(),
    guardian = await account();
  await link(student, child, 'student');
  await link(guardian, child, 'guardian');
  const l = await lesson(child);
  const seen = async (actor: Actor) => (await call(actor.token, 200, l.path)).summary;
  return { t, child, student, guardian, l, seen };
}

test('a draft stays with the teacher until it is approved', opts, async () => {
  const { t, student, guardian, l, seen } = await scene();
  const first = await read(t, l.summary);
  deepStrictEqual(
    [first.version, first.evaluation, first.practice, first.visibility, first.plus],
    [0, 'Ders sonu değerlendirmesi', 'Sonraki hedef', 'private', true],
  );
  equal(await db.lessonSummary.count({ where: { lessonId: l.id } }), 0, 'Reading stores nothing');

  await write(t.token, 201, l.summary, { action: 'draft', version: 0, ...text });
  const draft = await read(t, l.summary);
  deepStrictEqual([draft.version, draft.evaluation, draft.visibility], [1, text.evaluation, 'private']);
  for (const reader of [student, guardian]) {
    const detail = await call(reader.token, 200, l.path);
    equal(detail.summary, undefined);
    equal(JSON.stringify(detail).includes(text.evaluation), false);
    const record = await call(reader.token, 200, '/learning/students/' + detail.studentId);
    equal(JSON.stringify(record).includes(text.evaluation), false);
    await call(reader.token, 403, l.summary);
  }
  equal(await seen(t), undefined);
});

for (const visibility of ['student', 'guardian', 'both'] as const) {
  test('an approved summary reaches only the chosen reader: ' + visibility, opts, async () => {
    const { t, student, guardian, l, seen } = await scene();
    await write(t.token, 201, l.summary, { action: 'share', version: 0, ...text, visibility });
    deepStrictEqual(await seen(student), visibility === 'guardian' ? undefined : text);
    deepStrictEqual(await seen(guardian), visibility === 'student' ? undefined : text);
    equal((await read(t, l.summary)).visibility, visibility);

    await write(t.token, 201, l.summary, { action: 'revoke', version: 1 });
    equal(await seen(student), undefined);
    equal(await seen(guardian), undefined);
    const back = await read(t, l.summary);
    deepStrictEqual([back.version, back.evaluation, back.visibility], [2, text.evaluation, 'private']);
  });
}

test('strangers and removed readers cannot reach a shared summary', opts, async () => {
  const { t, child, student, l, seen } = await scene();
  await write(t.token, 201, l.summary, { action: 'share', version: 0, ...text, visibility: 'both' });
  const other = await teacher();
  await plus(other);
  await call(other.token, 404, l.summary);
  await write(other.token, 404, l.summary, { action: 'revoke', version: 1 });
  const stranger = await account();
  await link(stranger, await t.child('Ece'), 'guardian');
  await call(stranger.token, 404, l.path);
  await call(secret(), 401, l.summary);
  await write(student.token, 403, l.summary, { action: 'revoke', version: 1 });

  deepStrictEqual(await seen(student), text);
  await db.invitation.updateMany({
    where: { studentId: child.id, role: 'student' },
    data: { revokedAt: new Date() },
  });
  await call(student.token, 404, l.path);
});

test('writing needs Plus, taking a text back does not', opts, async () => {
  const { t, guardian, l, seen } = await scene();
  const where = { userId: t.userId };
  const share = { action: 'share', version: 0, ...text, visibility: 'guardian' };
  await db.subscription.update({ where, data: { endsAt: days(-1) } });
  equal((await read(t, l.summary)).plus, false);
  for (const body of [share, { action: 'draft', version: 0, ...text }]) {
    equal((await write(t.token, 409, l.summary, body)).code, 'PLUS_REQUIRED');
  }
  equal(await db.lessonSummary.count({ where: { lessonId: l.id } }), 0);

  await db.subscription.update({ where, data: { endsAt: days(5) } });
  await write(t.token, 201, l.summary, share);
  await db.subscription.update({ where, data: { endsAt: days(-1) } });
  deepStrictEqual(await seen(guardian), text, 'An ended membership hides nothing already shared');
  await write(t.token, 201, l.summary, { action: 'revoke', version: 1 });
  equal(await seen(guardian), undefined);
});

test('stale, repeated and simultaneous changes never overwrite an approval', opts, async () => {
  const { t, l } = await scene();
  const body = { key: randomUUID(), action: 'share', version: 0, ...text, visibility: 'student' };
  await call(t.token, 201, l.summary, body);
  await call(t.token, 201, l.summary, body);
  equal((await read(t, l.summary)).version, 1);
  await call(t.token, 409, l.summary, { ...body, visibility: 'both' });
  // A shared text has to be taken back before it changes.
  await write(t.token, 409, l.summary, { action: 'draft', version: 1, ...text });
  await write(t.token, 409, l.summary, { ...body, key: randomUUID(), version: 1, visibility: 'both' });
  await write(t.token, 409, l.summary, { action: 'revoke', version: 0 });
  await write(t.token, 201, l.summary, { action: 'revoke', version: 1 });
  await write(t.token, 409, l.summary, { action: 'revoke', version: 2 });

  const results = await Promise.all(
    ['A', 'B'].map((evaluation) =>
      fetch(base + l.summary, {
        method: 'POST',
        headers: { 'content-type': 'application/json', authorization: 'Bearer ' + t.token },
        body: JSON.stringify({ key: randomUUID(), action: 'draft', version: 2, evaluation, practice: '' }),
      }),
    ),
  );
  deepStrictEqual(results.map((r) => r.status).sort(), [201, 409]);
  equal((await read(t, l.summary)).version, 3);
});

test('only a completed lesson with a text and a reader can be shared', opts, async () => {
  const { t, child, l } = await scene();
  const share = { action: 'share', version: 0, ...text, visibility: 'both' };
  for (const status of ['planned', 'active', 'cancelled', 'postponed'] as const) {
    const open = await lesson(child, status);
    await call(t.token, 409, open.summary);
    await write(t.token, 409, open.summary, share);
  }
  await write(t.token, 400, l.summary, { ...share, visibility: 'private' });
  await write(t.token, 400, l.summary, { ...share, evaluation: ' ', practice: '' });
  await write(t.token, 400, l.summary, { ...share, evaluation: 'a'.repeat(1001) });
  equal((await read(t, l.summary)).version, 0);
});

test('a later correction leaves the approved text alone', opts, async () => {
  const { t, student, l, seen } = await scene();
  await write(t.token, 201, l.summary, { action: 'share', version: 0, ...text, visibility: 'student' });
  await write(t.token, 201, l.path + '/correct', {
    version: 1,
    attended: true,
    topic: 'Türev',
    evaluation: 'Düzeltilmiş özel değerlendirme',
    goal: '',
    seconds: 3600,
    reason: 'Düzeltme',
  });
  deepStrictEqual(await seen(student), text);
});
