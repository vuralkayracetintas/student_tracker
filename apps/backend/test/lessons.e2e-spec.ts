import { deepStrictEqual, equal } from 'node:assert/strict';
import { randomUUID } from 'node:crypto';
import { afterEach, beforeEach, test } from 'node:test';
import { createApp } from '../src/create-app';
import { Database } from '../src/auth/database';
import { digest, secret } from '../src/auth/session';

const url = process.env.DD_TEST_DATABASE_URL;
const opts = { skip: !url && 'Set DD_TEST_DATABASE_URL for isolated PostgreSQL tests' };
let app: Awaited<ReturnType<typeof createApp>>;
let db: Database;
let base: string;
// Isolate per-IP rate counters, including the dedicated limit test.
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

async function teacher() {
  const token = secret();
  const user = await db.user.create({
    data: { email: randomUUID() + '@example.test', passwordHash: 'unused' },
  });
  const workspace = await db.workspace.create({
    data: {
      name: 'Test',
      ownerId: user.id,
      memberships: { create: { userId: user.id, roles: { create: { role: 'teacher' } } } },
    },
    include: { memberships: true },
  });
  const membershipId = workspace.memberships[0].id;
  const key = { digest: digest(token) };
  await db.session.create({ data: { ...key, userId: user.id, membershipId, role: 'teacher' } });
  return { token, email: user.email, userId: user.id, workspaceId: workspace.id, key, membershipId };
}

async function user() {
  const token = secret();
  const row = await db.user.create({
    data: { email: randomUUID() + '@example.test', passwordHash: 'unused' },
  });
  await db.session.create({ data: { userId: row.id, digest: digest(token) } });
  return { token, email: row.email, userId: row.id };
}

async function request(token: string, status: number | null, path: string, data?: object) {
  const res = await fetch(base + path, {
    method: path === '/me/context' ? 'PUT' : data ? 'POST' : 'GET',
    headers: { 'content-type': 'application/json', authorization: 'Bearer ' + token },
    body: data && JSON.stringify(data),
  });
  equal(res.headers.get('cache-control'), 'no-store');
  if (status !== null) equal(res.status, status, path + ' returned ' + res.status);
  const result = res.status === 204 ? null : ((await res.json()) as any);
  return status === null ? res.status : result;
}

async function child(token: string, fullName = 'Örnek Işık') {
  const { id } = await request(token, 201, '/students', { fullName, subject: 'Fen', goal: 'Özel hedef' });
  const path = '/students/' + id + '/invitations';
  return {
    path,
    id,
    issue: (email: string, role = 'guardian', status = 201) => request(token, status, path, { email, role }),
    revoke: (invitationId: string, linked = false) =>
      request(token, 204, path + '/' + invitationId + '/revoke', { linked }),
  };
}
const accept = '/invitations/accept';
const me = (token: string) => request(token, 200, '/me');
async function select(token: string, role: string) {
  const membershipId = (await me(token)).memberships[0].id;
  await request(token, 200, '/me/context', { membershipId, role });
  return membershipId;
}

const time = { startsAt: '2026-01-05T09:00:00.000Z', zone: 'Europe/Istanbul', minutes: 60 };
const slot = { ...time, location: 'Sınıf', online: false };
const plan = (studentId: string) => ({
  ...slot,
  studentId,
  key: randomUUID(),
  pricing: 'free',
  rate: 0,
  count: 1,
  intervalWeeks: 1,
});
const list = '/lessons?from=2026-01-05T00:00:00.000Z';
async function link(a: Awaited<ReturnType<typeof user>>, c: Awaited<ReturnType<typeof child>>, role: string) {
  const { code, invitation } = await c.issue(a.email, role);
  await request(a.token, 204, accept, { code });
  await select(a.token, role);
  return invitation.id;
}
const result = { version: 1, attended: true, topic: 'Alan', evaluation: 'Özel', goal: 'Çevre' };
test('program, visibility, direct attachments and revocation with a second child', opts, async () => {
  const { token } = await teacher(),
    other = await teacher(),
    c = await child(token);
  const { id } = await request(token, 201, '/lessons', plan(c.id));
  const path = '/lessons/' + id;
  const student = await user(),
    guardian = await user();
  await link(student, c, 'student');
  const connection = await link(guardian, c, 'guardian');
  await link(guardian, await child(token), 'guardian');
  equal((await request(student.token, 200, list)).items[0].id, id);
  equal((await request(token, 200, list)).pending.length, 1);
  await request(other.token, 404, path);
  await request(student.token, 403, path + '/transition', { key: randomUUID(), action: 'start', version: 0 });
  for (const visibility of ['private', 'student', 'guardian', 'both']) {
    await request(token, 201, path + '/notes', {
      key: randomUUID(),
      text: visibility,
      attachment: 'YWJj',
      ...(visibility !== 'private' && { visibility }),
    });
  }
  const notes = (await request(token, 200, path)).notes;
  equal(notes.length, 4);
  await request(other.token, 404, path + '/notes/' + notes[3].id + '/attachment');
  for (const [actor, role] of [
    [student.token, 'student'],
    [guardian.token, 'guardian'],
  ]) {
    const view = await request(actor, 200, path);
    equal(view.notes.length, 2);
    equal(view.version, undefined);
    for (const note of view.notes) {
      equal(note.hasAttachment, true);
      equal(note.attachment, undefined);
    }
    for (const note of notes) {
      const allowed = [role, 'both'].includes(note.visibility);
      const file = await request(actor, allowed ? 200 : 404, path + '/notes/' + note.id + '/attachment');
      equal(file.attachment, allowed ? 'YWJj' : undefined);
    }
  }
  await c.revoke(connection, true);
  await request(guardian.token, 404, path);
  await request(guardian.token, 404, path + '/notes/' + notes[3].id + '/attachment');
  equal((await request(guardian.token, 200, list)).items.length, 0);
});
test(
  'concurrent identical and different completion keys, corrections and package rollback',
  opts,
  async () => {
    const { token } = await teacher(),
      c = await child(token);
    const { id } = await request(token, 201, '/lessons', { ...plan(c.id), pricing: 'package' });
    const path = '/lessons/' + id;
    await request(token, 201, path + '/transition', { key: randomUUID(), action: 'start', version: 0 });
    const payload = { ...result, key: randomUUID() };
    await request(token, 409, path + '/complete', payload);
    equal((await request(token, 200, path)).status, 'active');
    await db.student.update({ where: { id: c.id }, data: { packageCredits: 1 } });
    const race = await Promise.all(
      [payload, payload].map((body) => request(token, null, path + '/complete', body)),
    );
    deepStrictEqual(race, [201, 201]);
    await request(token, 409, path + '/complete', { ...payload, attended: false });
    await request(token, 409, path + '/complete', { ...payload, key: randomUUID() });
    const balance = async () => (await db.student.findUniqueOrThrow({ where: { id: c.id } })).packageCredits;
    equal(await balance(), 0);
    const correction = {
      ...result,
      version: 2,
      attended: false,
      seconds: 0,
      reason: 'Yoklama',
      key: randomUUID(),
    };
    await request(token, 201, path + '/correct', correction);
    await request(token, 201, path + '/correct', correction);
    equal(await balance(), 1);
    await request(token, 201, path + '/correct', {
      ...correction,
      key: randomUUID(),
      version: 3,
      chargeAbsent: true,
    });
    equal(await balance(), 0);
    equal(await db.lessonRevision.count({ where: { lessonId: id } }), 3);
    equal((await request(token, 200, list)).pending.length, 0);
  },
);
test('two distinct keys race on completion and preserve one hourly result', opts, async () => {
  const { token } = await teacher(),
    c = await child(token);
  const { id } = await request(token, 201, '/lessons', { ...plan(c.id), pricing: 'hourly', rate: 10001 });
  const path = '/lessons/' + id;
  for (const [version, action] of ['start', 'pause', 'resume', 'pause'].entries()) {
    await request(token, 201, path + '/transition', { key: randomUUID(), action, version });
  }
  await db.lesson.update({ where: { id }, data: { elapsedMs: 1800000 } });
  const race = await Promise.all(
    [1, 2].map(() => request(token, null, path + '/complete', { ...result, version: 4, key: randomUUID() })),
  );
  deepStrictEqual(race.sort(), [201, 409]);
  equal((await request(token, 200, path)).amount, 5001);
  equal(await db.lessonRevision.count({ where: { lessonId: id } }), 1);
});
test('series, hours, rollback and single linked makeup', opts, async () => {
  const { token } = await teacher(),
    c = await child(token);
  await request(token, 201, '/lessons/hours', {
    key: randomUUID(),
    zone: time.zone,
    start: 600,
    end: 1020,
    weekdays: [1],
    gap: 15,
    holidays: ['2026-01-19'],
  });
  await request(token, 409, '/lessons', { ...plan(c.id), count: 3 });
  equal((await request(token, 200, list)).items.length, 0);
  const { id } = await request(token, 201, '/lessons', { ...plan(c.id), count: 2 });
  await request(token, 409, '/lessons', { ...plan(c.id), startsAt: '2026-01-05T10:10:00Z' });
  const path = '/lessons/' + id + '/transition';
  await request(token, 201, path, { key: randomUUID(), action: 'postpone', scope: 'following', version: 0 });
  const makeup = { ...slot, action: 'makeup', version: 1 };
  await request(token, 201, path, { ...makeup, key: randomUUID() });
  await request(token, 409, path, { ...makeup, key: randomUUID(), startsAt: '2026-01-12T09:00:00Z' });
  equal((await request(token, 200, list)).pending.length, 2);
});
test('only linked student accepts a proposed time, collision is rechecked', opts, async () => {
  const { token } = await teacher(),
    c = await child(token),
    student = await user();
  await link(student, c, 'student');
  const { id } = await request(student.token, 201, '/lessons/requests', {
    ...time,
    studentId: c.id,
    key: randomUUID(),
  });
  const path = '/lessons/requests/' + id;
  await request(token, 201, path, { ...time, action: 'propose', key: randomUUID() });
  const guardian = await user();
  await link(guardian, c, 'guardian');
  await request(guardian.token, 403, path, { action: 'accept', key: randomUUID() });
  await request(student.token, 403, path, {
    ...time,
    startsAt: '2026-01-05T11:00:00Z',
    action: 'propose',
    key: randomUUID(),
  });
  await request(token, 409, path, { action: 'accept', key: randomUUID() });
  equal((await request(student.token, 200, list)).items.length, 0);
  const { id: reserved } = await request(token, 201, '/lessons', plan(c.id));
  await request(student.token, 409, path, { action: 'accept', key: randomUUID() });
  await request(token, 201, '/lessons/' + reserved + '/transition', {
    key: randomUUID(),
    version: 0,
    scope: 'one',
    action: 'cancel',
  });
  await request(student.token, 201, path, { action: 'accept', key: randomUUID() });
  const lessons = (await request(student.token, 200, list)).items;
  equal(lessons.length, 2);
  equal(lessons.find((lesson: { id: string }) => lesson.id !== reserved).startsAt, time.startsAt);
});

test('price is teacher-only and immutable after completion, unlink closes pending offers', opts, async () => {
  const { token } = await teacher(),
    c = await child(token),
    student = await user();
  const linkId = await link(student, c, 'student');
  const { id } = await request(student.token, 201, '/lessons/requests', {
    ...time,
    studentId: c.id,
    key: randomUUID(),
  });
  await c.revoke(linkId, true);
  await request(token, 409, '/lessons/requests/' + id, { action: 'accept', key: randomUUID() });
  const { id: lesson } = await request(token, 201, '/lessons', plan(c.id));
  const path = '/lessons/' + lesson;
  const input = { action: 'price', pricing: 'fixed', rate: 23123, key: randomUUID(), version: 0 };
  await request((await teacher()).token, 404, path + '/transition', input);
  await request(token, 201, path + '/transition', input);
  await request(token, 201, path + '/transition', { key: randomUUID(), action: 'start', version: 1 });
  await request(token, 201, path + '/complete', { ...result, key: randomUUID(), version: 2 });
  await request(token, 409, path + '/transition', { ...input, key: randomUUID(), version: 3 });
  equal((await request(token, 200, path)).amount, 23123);
});
test('concurrent reservations cannot overlap, rescheduling preserves completed history', opts, async () => {
  const { token } = await teacher(),
    c = await child(token);
  const race = await Promise.all(
    [1, 2].map(() => request(token, null, '/lessons', { ...plan(c.id), count: 2 })),
  );
  deepStrictEqual(race.sort(), [201, 409]);
  const first = (await request(token, 200, list)).items[0];
  const path = '/lessons/' + first.id;
  await request(token, 201, path + '/transition', { action: 'start', version: 0, key: randomUUID() });
  await request(token, 201, path + '/complete', { ...result, key: randomUUID() });
  const second = (await request(token, 200, list.replace('01-05', '01-12'))).items[0];
  await request(token, 201, '/lessons/' + second.id + '/transition', {
    ...slot,
    startsAt: '2026-01-12T10:00:00Z',
    action: 'reschedule',
    scope: 'series',
    version: 0,
    key: randomUUID(),
  });
  equal((await request(token, 200, path)).startsAt, time.startsAt);
  equal((await request(token, 200, path)).status, 'completed');
});

test('pending lesson with another running, net time, reversal and latest topic', opts, async () => {
  const { token } = await teacher(),
    c = await child(token);
  const { id } = await request(token, 201, '/lessons', {
    ...plan(c.id),
    count: 4,
    pricing: 'hourly',
    rate: 10001,
  });
  const second = (await request(token, 200, list.replace('01-05', '01-12'))).items[0];
  const active = '/lessons/' + second.id;
  await request(token, 201, active + '/transition', { action: 'start', version: 0, key: randomUUID() });
  const path = '/lessons/' + id;
  const body = { ...result, version: 0, key: randomUUID() };
  equal((await request(token, 409, path + '/complete', body)).code, 'DURATION_REQUIRED');
  await request(token, 201, path + '/complete', { ...body, seconds: 1800 });
  equal((await request(token, 200, path)).amount, 5001);
  await request(token, 400, path + '/correct', {
    ...result,
    seconds: 3600,
    reason: '   ',
    key: randomUUID(),
  });
  await request(token, 201, path + '/correct', {
    ...result,
    version: 1,
    topic: 'Üçgen',
    reason: 'Süre',
    seconds: 3600,
    key: randomUUID(),
  });
  const revision = await db.lessonRevision.findFirstOrThrow({ where: { lessonId: id, version: 2 } });
  equal(revision.reverseAmount, -5001n);
  equal(revision.amount, 10001n);
  const text = 'Yalnız önceki derse ait özel not';
  await request(token, 201, path + '/notes', { key: randomUUID(), text });
  equal((await request(token, 200, path)).notes[0].hasAttachment, false);
  deepStrictEqual((await request(token, 200, active)).previous, [{ text }]);
  for (const role of ['student', 'guardian']) {
    const linked = await user();
    await link(linked, c, role);
    const detail = await request(linked.token, 200, path);
    equal(detail.topic, 'Üçgen');
    for (const field of ['evaluation', 'goal', 'amount', 'credits', 'topics', 'version'])
      equal(detail[field], undefined);
    const upcoming = await request(linked.token, 200, active);
    deepStrictEqual(upcoming.previous, []);
    equal(upcoming.topics, undefined);
  }
  deepStrictEqual((await request(token, 200, active)).topics, [{ startsAt: time.startsAt, topic: 'Üçgen' }]);
  const third = (await request(token, 200, list.replace('01-05', '01-19'))).items[0];
  await request(token, 201, '/lessons/' + third.id + '/complete', {
    ...body,
    key: randomUUID(),
    attended: false,
  });
  equal((await request(token, 200, '/lessons/' + third.id)).amount, 0);
  await request(token, 201, active + '/complete', { ...result, key: randomUUID(), topic: '' });
  const fourth = (await request(token, 200, list.replace('01-05', '01-26'))).items[0];
  deepStrictEqual((await request(token, 200, '/lessons/' + fourth.id)).topics, [
    { startsAt: time.startsAt, topic: 'Üçgen' },
  ]);
});
test(
  'manual seconds cannot bypass a normal timer and forgotten timers need explicit confirmation',
  opts,
  async () => {
    const { token } = await teacher(),
      c = await child(token);
    const { id } = await request(token, 201, '/lessons', { ...plan(c.id), pricing: 'hourly', rate: 3600 });
    const path = '/lessons/' + id;
    await request(token, 201, path + '/transition', { action: 'start', version: 0, key: randomUUID() });
    const body = { ...result, key: randomUUID() };
    await request(token, 409, path + '/complete', { ...body, seconds: 400 });
    await db.lesson.update({ where: { id }, data: { elapsedMs: 90000000 } });
    equal((await request(token, 409, path + '/complete', body)).code, 'DURATION_REQUIRED');
    await request(token, 400, path + '/complete', { ...body, seconds: 90000 });
    await request(token, 201, path + '/complete', { ...body, seconds: 3500 });
    equal((await request(token, 200, path)).amount, 3500);
  },
);
test(
  'bulk cancellation protects pending history and future plans cannot be completed directly',
  opts,
  async () => {
    const { token } = await teacher(),
      c = await child(token);
    const { id } = await request(token, 201, '/lessons', { ...plan(c.id), count: 3 });
    const second = (await request(token, 200, list.replace('01-05', '01-12'))).items[0];
    const third = (await request(token, 200, list.replace('01-05', '01-19'))).items[0];
    for (const [i, row] of [second, third].entries()) {
      const start = Date.now() + (i + 1) * 604800000;
      await db.lesson.update({
        where: { id: row.id },
        data: { startsAt: new Date(start), endsAt: new Date(start + 3600000) },
      });
    }
    await request(token, 409, '/lessons/' + second.id + '/complete', {
      ...result,
      version: 0,
      seconds: 3600,
      key: randomUUID(),
    });
    await request(token, 201, '/lessons/' + second.id + '/transition', {
      action: 'cancel',
      scope: 'series',
      version: 0,
      key: randomUUID(),
    });
    equal((await request(token, 200, '/lessons/' + third.id)).status, 'cancelled');
    equal((await request(token, 200, '/lessons/' + id)).status, 'planned');
  },
);

test('rescheduling this and following creates an independent series for subsequent edits', opts, async () => {
  const { token } = await teacher(),
    c = await child(token);
  const instant = (day: number, hour: number) => new Date(Date.UTC(2090, 0, day, hour)).toISOString();
  await request(token, 201, '/lessons', { ...plan(c.id), startsAt: instant(2, 9), count: 4 });
  const read = () => db.lesson.findMany({ where: { studentId: c.id }, orderBy: { startsAt: 'asc' } });
  const [first, , third] = await read();
  const move = (id: string, scope: string, version: number, startsAt: string) =>
    request(token, 201, '/lessons/' + id + '/transition', {
      ...slot,
      action: 'reschedule',
      key: randomUUID(),
      version,
      scope,
      startsAt,
    });
  await move(third.id, 'following', 0, instant(17, 10));
  await move(first.id, 'series', 0, instant(4, 8));
  const rows = await read();
  deepStrictEqual(
    rows.map((row) => row.startsAt.toISOString()),
    [instant(4, 8), instant(11, 8), instant(17, 10), instant(24, 10)],
  );
  equal(rows[2].seriesId !== null && rows[2].seriesId !== first.seriesId, true);
  equal(rows[2].seriesId, rows[3].seriesId);
  await move(third.id, 'series', 1, instant(18, 11));
  deepStrictEqual(
    (await read()).map((row) => row.startsAt.toISOString()),
    [instant(4, 8), instant(11, 8), instant(18, 11), instant(25, 11)],
  );
});

test(
  'undoing a start requires teacher confirmation, keeps notes and does not record attendance or charges',
  opts,
  async () => {
    const { token } = await teacher(),
      c = await child(token),
      student = await user();
    await link(student, c, 'student');
    const { id } = await request(token, 201, '/lessons', { ...plan(c.id), pricing: 'package' });
    const path = '/lessons/' + id;
    await request(token, 201, path + '/notes', { key: randomUUID(), text: 'Hazırlık' });
    const undo = { key: randomUUID(), version: 0, action: 'undoStart', confirmed: true };
    await request(token, 409, path + '/transition', undo);
    await request(token, 201, path + '/transition', { key: randomUUID(), action: 'start', version: 0 });
    await request(token, 201, path + '/transition', { key: randomUUID(), action: 'pause', version: 1 });
    await db.lesson.update({ where: { id }, data: { elapsedMs: 2400000 } });
    const body = { ...undo, version: 2 };
    await request(student.token, 403, path + '/transition', body);
    await request(token, 400, path + '/transition', { ...body, confirmed: false });
    await request(token, 201, path + '/transition', body);
    await request(token, 201, path + '/transition', body);
    const row = await request(token, 200, path);
    equal(row.status, 'planned');
    equal(row.seconds, 0);
    equal(row.running, false);
    equal(row.notes[0].text, 'Hazırlık');
    equal(row.attended, undefined);
    equal(row.amount, undefined);
    equal((await request(student.token, 200, path)).attended, undefined);
    equal(await db.lessonRevision.count({ where: { lessonId: id } }), 0);
    await request(token, 409, path + '/complete', { ...result, version: 2, key: randomUUID() });
    await request(token, 201, path + '/transition', { key: randomUUID(), action: 'start', version: 3 });
    await request(token, 201, path + '/transition', { ...body, key: randomUUID(), version: 4 });
    equal((await request(token, 200, path)).seconds, 0);
  },
);

test('retract and share only the selected note and attachment with a new audience', opts, async () => {
  const { token } = await teacher(),
    c = await child(token),
    student = await user(),
    guardian = await user();
  await link(student, c, 'student');
  await link(guardian, c, 'guardian');
  const { id } = await request(token, 201, '/lessons', { ...plan(c.id), count: 2 });
  const path = '/lessons/' + id;
  await request(token, 201, path + '/notes', {
    key: randomUUID(),
    text: 'Örnek',
    visibility: 'both',
    attachment: 'YWJj',
  });
  const noteId = (await request(token, 200, path)).notes[0].id;
  const file = path + '/notes/' + noteId + '/attachment';
  const change = { action: 'noteVisibility', noteId, key: randomUUID(), version: 0, visibility: 'private' };
  const other = (await request(token, 200, list.replace('01-05', '01-12'))).items[0];
  await request(token, 404, '/lessons/' + other.id + '/transition', change);
  await request((await teacher()).token, 404, path + '/transition', change);
  for (const actor of [student, guardian]) {
    await request(actor.token, 403, path + '/transition', change);
    await request(actor.token, 200, file);
  }
  await request(token, 201, path + '/transition', change);
  for (const actor of [student, guardian]) {
    equal((await request(actor.token, 200, path)).notes.length, 0);
    await request(actor.token, 404, file);
  }
  await request(token, 200, file);
  await request(token, 409, path + '/transition', { ...change, visibility: 'guardian', key: randomUUID() });
  await request(token, 201, path + '/transition', {
    ...change,
    visibility: 'guardian',
    version: 1,
    key: randomUUID(),
  });
  await request(token, 201, path + '/transition', change);
  equal((await request(guardian.token, 200, path)).notes[0].visibility, 'guardian');
  equal((await request(guardian.token, 200, file)).attachment, 'YWJj');
  await request(student.token, 404, file);
  equal((await request(student.token, 200, path)).notes.length, 0);
});

test('an empty package cannot turn free absence into charged attendance', opts, async () => {
  const { token } = await teacher(),
    c = await child(token);
  const { id } = await request(token, 201, '/lessons', { ...plan(c.id), pricing: 'package' });
  const path = '/lessons/' + id;
  await request(token, 201, path + '/complete', {
    ...result,
    attended: false,
    version: 0,
    key: randomUUID(),
  });
  const failure = await request(token, 409, path + '/correct', {
    ...result,
    key: randomUUID(),
    seconds: 3600,
    reason: 'Yoklama',
  });
  equal(failure.code, 'PACKAGE_EMPTY');
  const row = await request(token, 200, path);
  equal(row.attended, false);
  equal(row.credits, 0);
  equal(row.version, 1);
  equal(await db.lessonRevision.count({ where: { lessonId: id } }), 1);
});

test('unlink and proposed time acceptance serialize without stale access', opts, async () => {
  const { token } = await teacher(),
    c = await child(token),
    student = await user();
  const connection = await link(student, c, 'student');
  const { id } = await request(student.token, 201, '/lessons/requests', {
    ...time,
    studentId: c.id,
    key: randomUUID(),
  });
  const path = '/lessons/requests/' + id;
  await request(token, 201, path, { ...time, action: 'propose', key: randomUUID() });
  const body = { key: randomUUID(), action: 'accept' };
  const [code] = await Promise.all([request(student.token, null, path, body), c.revoke(connection, true)]);
  equal([201, 403, 404].includes(code), true);
  equal((await request(token, 200, list)).items.length, code === 201 ? 1 : 0);
  await request(student.token, 403, path, body);
  equal((await request(token, 200, list)).requests.length, 0);
});

test('undo and completion race on the same active lesson version', opts, async () => {
  const { token } = await teacher();
  const c = await child(token);
  const { id } = await request(token, 201, '/lessons', { ...plan(c.id), pricing: 'fixed', rate: 5000 });
  const path = '/lessons/' + id;
  await request(token, 201, path + '/transition', { key: randomUUID(), action: 'start', version: 0 });
  const [undo, complete] = await Promise.all([
    request(token, null, path + '/transition', {
      action: 'undoStart',
      confirmed: true,
      version: 1,
      key: randomUUID(),
    }),
    request(token, null, path + '/complete', { ...result, key: randomUUID() }),
  ]);
  deepStrictEqual([undo, complete].sort(), [201, 409]);
  const row = await request(token, 200, path);
  equal(row.version, 2);
  equal(row.status, undo === 201 ? 'planned' : 'completed');
  equal(row.amount, undo === 201 ? undefined : 5000);
  equal(await db.lessonRevision.count({ where: { lessonId: id } }), undo === 201 ? 0 : 1);
});

test('concurrent audiences cannot both acquire the same private attachment', opts, async () => {
  const { token } = await teacher();
  const c = await child(token);
  const { id } = await request(token, 201, '/lessons', plan(c.id));
  const path = '/lessons/' + id;
  const student = await user();
  const guardian = await user();
  await link(student, c, 'student');
  await link(guardian, c, 'guardian');
  await request(token, 201, path + '/notes', { key: randomUUID(), text: 'Örnek', attachment: 'YWJj' });
  const noteId = (await request(token, 200, path)).notes[0].id;
  const file = path + '/notes/' + noteId + '/attachment';
  const codes = await Promise.all(
    ['student', 'guardian'].map((visibility) =>
      request(token, null, path + '/transition', {
        action: 'noteVisibility',
        noteId,
        version: 0,
        key: randomUUID(),
        visibility,
      }),
    ),
  );
  deepStrictEqual([...codes].sort(), [201, 409]);
  for (const [index, actor] of [student, guardian].entries()) {
    const allowed = codes[index] === 201;
    equal((await request(actor.token, 200, path)).notes.length, allowed ? 1 : 0);
    await request(actor.token, allowed ? 200 : 404, file);
  }
});

const classroom = '/classroom';
const groups = classroom + '/groups';
const assignments = classroom + '/assignments';
const groupInput = (...students: string[]) => ({
  key: randomUUID(),
  name: 'Deneme grubu',
  subject: 'Fizik',
  students,
});
const work = { title: 'Hareket', text: 'Sayfa 8', type: 'pages', dueAt: '2025-01-01T10:00:00Z' };
test(
  'DD07 group snapshots, private notes, joint attendance, individual price and correction',
  opts,
  async () => {
    const { token } = await teacher(),
      other = await teacher();
    const a = await child(token, 'Ada'),
      b = await child(token, 'Ece'),
      foreign = await child(other.token);
    const student = await user(),
      guardian = await user();
    await link(student, a, 'student');
    await link(guardian, b, 'guardian');
    await request(token, 404, groups, groupInput(a.id, foreign.id));
    await request(token, 400, groups, groupInput(a.id, a.id));
    const { id: groupId } = await request(token, 201, groups, groupInput(a.id, b.id));
    const { studentId, ...fields } = plan(a.id);
    const data = { ...fields, groupId, groupVersion: 0, pricing: 'fixed', rate: 5000, count: 2 };
    const { id } = await request(token, 201, '/lessons', data);
    await request(token, 409, '/lessons', plan(a.id));
    await request(token, 201, groups + '/' + groupId, { ...groupInput(b.id), version: 0 });
    await request(token, 409, groups + '/' + groupId, { ...groupInput(a.id), version: 0 });
    await request(token, 409, '/lessons', { ...data, key: randomUUID(), startsAt: '2027-02-04T10:00:00Z' });
    equal((await request(token, 200, list)).items.length, 1);
    const path = '/lessons/' + id;
    const detail = await request(token, 200, path);
    equal(detail.participants.length, 2);
    const aa = '/lessons/' + (await request(student.token, 200, list)).items[0].id;
    const bb = '/lessons/' + (await request(guardian.token, 200, list)).items[0].id;
    await request(guardian.token, 404, aa);
    await request(student.token, 404, bb);
    await request(token, 201, aa + '/notes', { key: randomUUID(), text: 'Kişisel', visibility: 'both' });
    equal((await request(guardian.token, 200, bb)).notes.length, 0);
    equal((await request(student.token, 200, aa)).participants, undefined);
    await request(token, 201, aa + '/transition', {
      key: randomUUID(),
      action: 'price',
      version: 0,
      pricing: 'package',
      rate: 0,
    });
    await request(token, 201, bb + '/transition', { key: randomUUID(), action: 'start', version: 0 });
    const active = await request(token, 200, path);
    equal((await request(token, 200, aa)).status, 'active');
    const participants = active.participants.map((p: any) => ({
      id: p.id,
      version: p.version,
      attended: p.fullName === 'Ada',
      evaluation: '',
      goal: '',
    }));
    const body = {
      key: randomUUID(),
      topic: 'Kuvvet',
      participants,
      homework: { ...work, lessonIds: participants.map((p: any) => p.id) },
    };
    await request(token, 409, path + '/attendance', { ...body, participants: participants.slice(1) });
    await request(token, 409, bb + '/complete', { ...result, key: randomUUID() });
    await request(token, 409, path + '/attendance', body);
    equal((await request(token, 200, bb)).status, 'active');
    equal((await request(token, 200, classroom)).assignments.length, 0);
    await db.student.update({ where: { id: a.id }, data: { packageCredits: 1 } });
    deepStrictEqual(
      await Promise.all([body, body].map((x) => request(token, null, path + '/attendance', x))),
      [201, 201],
    );
    const first = await request(token, 200, aa);
    equal(first.credits, 1);
    deepStrictEqual(first.homework, [work.title]);
    const created = await request(token, 200, classroom);
    equal(created.assignments.length, 1);
    equal(created.assignments[0].recipients.length, 2);
    const recipient = created.assignments[0].recipients.find((r: any) => r.studentId === a.id);
    await request(token, 201, classroom + '/recipients/' + recipient.id, {
      key: randomUUID(),
      status: 'submitted',
      version: 0,
    });
    const absent = await request(token, 200, bb);
    equal(absent.attended, false);
    equal(absent.amount, 0);
    await request(token, 201, bb + '/correct', {
      ...result,
      key: randomUUID(),
      version: absent.version,
      seconds: 3600,
      reason: 'Yoklama düzeltmesi',
    });
    equal((await request(token, 200, bb)).amount, 5000);
    const unaffected = await request(token, 200, aa);
    equal(unaffected.version, first.version);
    equal(unaffected.credits, 1);
    deepStrictEqual(unaffected.checks, [work.title]);
    equal((await request(token, 200, bb)).checks.length, 0);
    equal((await db.student.findUniqueOrThrow({ where: { id: a.id } })).packageCredits, 0);
    equal((await request(guardian.token, 200, bb)).amount, undefined);
  },
);

test('DD07 independent hand-ins, history, private files and teacher-only materials', opts, async () => {
  const { token } = await teacher(),
    other = await teacher();
  const a = await child(token),
    b = await child(token),
    student = await user();
  await link(student, a, 'student');
  const { id: groupId } = await request(token, 201, groups, groupInput(a.id, b.id));
  const target = { groupId, groupVersion: 0 };
  await request(other.token, 404, assignments, { ...work, ...target, key: randomUUID() });
  const materials = classroom + '/materials';
  const item = {
    key: randomUUID(),
    title: 'Kaynak',
    text: 'Test',
    type: 'photo',
    kind: 'file',
    studentId: a.id,
    url: 'https://example.test',
    image: 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
  };
  const { id: file } = await request(token, 201, materials, item);
  const image = materials + '/' + file + '/image';
  await request(other.token, 404, image);
  await request(student.token, 403, image);
  await request(student.token, 403, classroom);
  equal((await request(token, 200, image)).image, item.image);
  await request(token, 404, assignments, { ...work, ...target, key: randomUUID(), materialId: file });
  const { studentId, ...template } = item;
  const { id: materialId } = await request(token, 201, materials, {
    ...template,
    key: randomUUID(),
    kind: 'template',
  });
  const payload = { ...work, ...target, key: randomUUID(), materialId };
  await Promise.all([payload, payload].map((x) => request(token, 201, assignments, x)));
  await request(token, 201, groups + '/' + groupId, { ...groupInput(b.id), version: 0 });
  const board = () => request(token, 200, classroom);
  const data = await board();
  equal(data.assignments.length, 1);
  equal(data.materials[0].image, undefined);
  const [one, two] = data.assignments[0].recipients;
  const path = classroom + '/recipients/' + one.id;
  const handIn = { status: 'submitted', key: randomUUID(), version: 0 };
  await request(other.token, 404, path, handIn);
  await request(student.token, 403, path, handIn);
  await request(token, 201, path, handIn);
  await request(token, 201, classroom + '/recipients/' + two.id, { ...handIn, key: randomUUID() });
  await request(token, 409, path, { ...handIn, key: randomUUID() });
  const grade = { correct: 5, wrong: 1, blank: 0, feedback: 'Yeniden çöz', status: 'revise' };
  await request(token, 201, path, { ...grade, key: randomUUID(), version: 1 });
  await request(token, 201, path, { ...handIn, key: randomUUID(), version: 2 });
  await request(token, 201, path, { ...grade, status: 'completed', key: randomUUID(), version: 3 });
  const rows = (await board()).assignments[0].recipients;
  const done = rows.find((r: any) => r.id === one.id),
    untouched = rows.find((r: any) => r.id === two.id);
  equal(done.status, 'completed');
  equal(done.late, true);
  equal(done.history.length, 4);
  equal(untouched.status, 'submitted');
  equal(untouched.version, 1);
});

test('DD07 a non-primary member controls the whole series, group makeup and timer', opts, async () => {
  const { token } = await teacher();
  const a = await child(token),
    b = await child(token);
  const { id: groupId } = await request(token, 201, groups, groupInput(a.id, b.id));
  const { studentId, ...fields } = plan(a.id);
  const { id } = await request(token, 201, '/lessons', {
    ...fields,
    groupId,
    groupVersion: 0,
    startsAt: '2090-01-03T08:00:00Z',
    count: 2,
  });
  const { participants } = await request(token, 200, '/lessons/' + id);
  const secondary = participants.find((p: any) => p.id !== id);
  const path = '/lessons/' + secondary.id + '/transition';
  const act = (action: string, version: number, extra: object = {}) =>
    request(token, 201, path, { action, version, key: randomUUID(), ...extra });
  await act('reschedule', 0, { ...slot, startsAt: '2090-01-04T08:00:00Z', scope: 'series' });
  const moved = await db.lesson.findMany({
    where: { workspaceId: (await db.lesson.findUniqueOrThrow({ where: { id } })).workspaceId },
  });
  equal(moved.length, 4);
  equal(moved.filter((r) => r.startsAt.toISOString() === '2090-01-04T08:00:00.000Z').length, 2);
  equal(moved.filter((r) => r.startsAt.toISOString() === '2090-01-11T08:00:00.000Z').length, 2);
  await act('start', 1);
  await act('pause', 2);
  equal((await request(token, 200, '/lessons/' + id)).running, false);
  await act('resume', 3);
  await act('undoStart', 4, { confirmed: true });
  equal((await request(token, 200, '/lessons/' + id)).status, 'planned');
  await act('postpone', 5, { scope: 'one' });
  const makeup = await act('makeup', 6, { ...slot, startsAt: '2090-01-05T08:00:00Z' });
  equal((await request(token, 200, '/lessons/' + makeup.id)).participants.length, 2);
  await request(token, 409, '/lessons/' + id + '/transition', {
    action: 'makeup',
    version: 6,
    key: randomUUID(),
    ...slot,
  });
});

test(
  'DD07 personal assignment on completion is atomic and never repeated by a correction',
  opts,
  async () => {
    const { token } = await teacher();
    const a = await child(token);
    const { id } = await request(token, 201, '/lessons', plan(a.id));
    const path = '/lessons/' + id;
    const body = { ...result, key: randomUUID(), version: 0, seconds: 720, homework: work };
    await request(token, 201, path + '/complete', body);
    await request(token, 201, path + '/complete', body);
    await request(token, 201, path + '/correct', {
      ...result,
      key: randomUUID(),
      seconds: 600,
      reason: 'Süre',
    });
    const data = await request(token, 200, classroom);
    equal(data.assignments.length, 1);
    equal(data.assignments[0].recipients[0].studentId, a.id);
  },
);

test(
  'DD07 M2 package empty returns all failing lessonIds, pricing per participant, and rolls back',
  opts,
  async () => {
    const { token } = await teacher();
    const a = await child(token),
      b = await child(token),
      c = await child(token);
    await db.student.update({ where: { id: b.id }, data: { packageCredits: 1 } });
    const { id: groupId } = await request(token, 201, groups, groupInput(a.id, b.id, c.id));
    const { studentId, ...fields } = plan(a.id);
    const { id } = await request(token, 201, '/lessons', {
      ...fields,
      groupId,
      groupVersion: 0,
      pricing: 'package',
      rate: 0,
    });
    const detail = await request(token, 200, '/lessons/' + id);
    equal(detail.participants.length, 3);
    for (const p of detail.participants) equal(p.pricing, 'package');
    const body = {
      key: randomUUID(),
      topic: 'Paket testi',
      seconds: 900,
      participants: detail.participants.map((p: any) => ({
        id: p.id,
        version: p.version,
        attended: true,
        chargeAbsent: false,
        evaluation: '',
        goal: '',
      })),
    };
    const err = await request(token, 409, '/lessons/' + id + '/attendance', body);
    equal(err.code, 'PACKAGE_EMPTY');
    equal(err.lessonIds.length, 2);
    const bRow = await db.student.findUniqueOrThrow({ where: { id: b.id } });
    equal(bRow.packageCredits, 1);
    const revs = await db.lessonRevision.count({
      where: { lessonId: { in: detail.participants.map((p: any) => p.id) } },
    });
    equal(revs, 0);
  },
);

test('DD07 M3 large valid UTF-8 attendance payload exceeds 100KB default and succeeds', opts, async () => {
  const { token } = await teacher();
  const kids: { id: string }[] = [];
  for (let i = 0; i < 30; i++) kids.push(await child(token));
  const { id: groupId } = await request(token, 201, groups, groupInput(...kids.map((k) => k.id)));
  const { studentId, ...fields } = plan(kids[0].id);
  const { id } = await request(token, 201, '/lessons', { ...fields, groupId, groupVersion: 0 });
  const detail = await request(token, 200, '/lessons/' + id);
  const longTr = 'ş'.repeat(1000);
  const payload = {
    key: randomUUID(),
    topic: 'Büyük yoklama',
    seconds: 1200,
    participants: detail.participants.map((p: any) => ({
      id: p.id,
      version: p.version,
      attended: true,
      chargeAbsent: false,
      evaluation: longTr,
      goal: longTr,
    })),
  };
  equal(Buffer.byteLength(JSON.stringify(payload), 'utf8') > 120000, true);
  const res = await request(token, 201, '/lessons/' + id + '/attendance', payload);
  equal(res.id, id);
});

test(
  'DD07 L1 stable recipient order, guardian classroom 403, and concurrent attendance/review races',
  opts,
  async () => {
    const { token } = await teacher();
    const a = await child(token),
      b = await child(token);
    const guardian = await user();
    const inv = await a.issue(guardian.email, 'guardian');
    await request(guardian.token, 204, accept, { code: inv.code });
    await select(guardian.token, 'guardian');
    const png =
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==';
    const mat = await request(token, 201, classroom + '/materials', {
      key: randomUUID(),
      title: 'Kaynak',
      text: 'Not',
      type: 'photo',
      kind: 'resource',
      url: '',
      image: png,
    });
    // Guardian cannot access /classroom or material image
    await request(guardian.token, 403, classroom);
    await request(guardian.token, 403, classroom + '/materials/' + mat.id + '/image');

    const { id: groupId } = await request(token, 201, groups, groupInput(a.id, b.id));
    await request(token, 201, classroom + '/assignments', {
      key: randomUUID(),
      groupId,
      groupVersion: 0,
      ...work,
    });
    const before = (await request(token, 200, classroom)).assignments[0].recipients.map((r: any) => r.id);
    // Concurrent review with distinct keys -> one 201, one 409
    const recPath = classroom + '/recipients/' + before[1];
    const [r1, r2] = await Promise.all([
      request(token, null, recPath, { key: randomUUID(), version: 0, status: 'submitted' }),
      request(token, null, recPath, { key: randomUUID(), version: 0, status: 'submitted' }),
    ]);
    deepStrictEqual([r1, r2].sort(), [201, 409]);
    const after = (await request(token, 200, classroom)).assignments[0].recipients.map((r: any) => r.id);
    deepStrictEqual(after, before);

    // Concurrent group attendance with distinct keys -> one 201, one 409
    const { studentId, ...fields } = plan(a.id);
    const { id } = await request(token, 201, '/lessons', { ...fields, groupId, groupVersion: 0 });
    const detail = await request(token, 200, '/lessons/' + id);
    const mkBody = () => ({
      key: randomUUID(),
      topic: 'Yarış',
      seconds: 600,
      participants: detail.participants.map((p: any) => ({
        id: p.id,
        version: p.version,
        attended: true,
        chargeAbsent: false,
        evaluation: '',
        goal: '',
      })),
    });
    const [a1, a2] = await Promise.all([
      request(token, null, '/lessons/' + id + '/attendance', mkBody()),
      request(token, null, '/lessons/' + id + '/attendance', mkBody()),
    ]);
    deepStrictEqual([a1, a2].sort(), [201, 409]);
  },
);

test('DD07 a second roll call after the last credit is a conflict, not an empty package', opts, async () => {
  const { token } = await teacher();
  const a = await child(token),
    b = await child(token);
  const students = { id: { in: [a.id, b.id] } };
  await db.student.updateMany({ where: students, data: { packageCredits: 1 } });
  const { id: groupId } = await request(token, 201, groups, groupInput(a.id, b.id));
  const { studentId, ...fields } = plan(a.id);
  const { id } = await request(token, 201, '/lessons', {
    ...fields,
    groupId,
    groupVersion: 0,
    pricing: 'package',
    rate: 0,
  });
  const detail = await request(token, 200, '/lessons/' + id);
  const body = () => ({
    key: randomUUID(),
    topic: 'Son hak',
    seconds: 600,
    participants: detail.participants.map((p: any) => ({
      id: p.id,
      version: p.version,
      attended: true,
      evaluation: '',
      goal: '',
    })),
  });
  await request(token, 201, '/lessons/' + id + '/attendance', body());
  const error = await request(token, 409, '/lessons/' + id + '/attendance', body());
  deepStrictEqual(error, { code: 'LESSON_CONFLICT' });
  const balances = await db.student.findMany({ where: students, select: { packageCredits: true } });
  deepStrictEqual(balances.map((s) => s.packageCredits), [0, 0]);
});

test('DD07 oversized bodies return the documented 413 on both limits', opts, async () => {
  const { token } = await teacher();
  for (const [path, size] of [
    [groups, 200_000],
    ['/lessons/' + randomUUID() + '/attendance', 1_100_000],
  ] as const)
    deepStrictEqual(await request(token, 413, path, { x: 'a'.repeat(size) }), { code: 'PAYLOAD_TOO_LARGE' });
});
