import { deepStrictEqual, equal, ok } from 'node:assert/strict';
import { randomUUID } from 'node:crypto';
import { afterEach, beforeEach, test } from 'node:test';
import { Role } from '@prisma/client';
import { createApp } from '../src/create-app';
import { Database } from '../src/auth/database';
import { digest, secret } from '../src/auth/session';
import { view as contract } from '../src/learning/openapi';
import { report as reportContract } from '../src/reports/openapi';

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

const png =
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=';
const past = '2026-01-05T09:00:00.000Z';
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

async function classroom() {
  const t = await teacher();
  const a = await t.child('Ada'),
    b = await t.child('Ece');
  const { id: groupId } = await write(t.token, 201, '/classroom/groups', {
    name: 'Gizli grup',
    subject: 'Fizik',
    students: [a.id, b.id],
  });
  const student = await account(),
    guardian = await account();
  await link(student, a, 'student');
  const childLink = await link(guardian, a, 'guardian');
  return { t, a, b, groupId, student, guardian, childLink };
}
const work = { title: 'Alıştırma', text: 'Sayfa 5', type: 'questions', dueAt: future };
async function see(actor: Actor, id: string, status = 200) {
  const body = await call(actor.token, status, '/learning/students/' + id);
  // Undocumented fields fail here, so a private column cannot slip in unnoticed.
  return status === 200 ? contract.parse(body) as any : body;
}

test('DD08 a linked student and guardian read one child without private or group data', opts, async () => {
  const { t, a, b, groupId, student, guardian } = await classroom();
  const { id: lessonId } = await write(t.token, 201, '/lessons', {
    groupId,
    groupVersion: 0,
    startsAt: past,
    zone: 'Europe/Istanbul',
    minutes: 60,
    location: 'Sınıf',
    online: false,
    count: 1,
    intervalWeeks: 1,
    pricing: 'fixed',
    rate: 98765,
  });
  const detail = await call(t.token, 200, '/lessons/' + lessonId);
  const own = await db.lesson.findFirstOrThrow({ where: { meetingId: lessonId, studentId: a.id } });
  for (const visibility of ['private', 'student', 'guardian', 'both']) {
    await write(t.token, 201, '/lessons/' + own.id + '/notes', { text: 'not-' + visibility, visibility });
  }
  await write(t.token, 201, '/lessons/' + lessonId + '/attendance', {
    topic: 'Kuvvet',
    seconds: 3600,
    participants: detail.participants.map((p: any) => ({
      id: p.id,
      version: p.version,
      attended: p.id === own.id,
      evaluation: 'Gizli değerlendirme',
      goal: 'Gizli sonraki hedef',
    })),
  });
  for (const [actor, role] of [
    [student, 'student'],
    [guardian, 'guardian'],
  ] as const) {
    const { students } = await call(actor.token, 200, '/learning');
    deepStrictEqual(students, [{ id: a.id, fullName: 'Ada', subject: 'Fen' }]);
    const view = await see(actor, a.id);
    equal(view.lessons.length, 1);
    const [lesson] = view.lessons;
    equal(lesson.id, own.id);
    equal(lesson.attended, true);
    equal(lesson.topic, 'Kuvvet');
    equal(lesson.subject, 'Fizik');
    deepStrictEqual(lesson.notes.map((n: any) => n.text).sort(), ['not-both', 'not-' + role].sort());
    ok(!/98765|Gizli|Özel|Ece|rate|amount|not-private/.test(JSON.stringify(view)));
    equal('plan' in view, role === 'student');
    equal('requests' in view, role === 'student');
    await see(actor, b.id, 404);
  }
  await call(t.token, 403, '/learning');
  await see(t, a.id, 403);
});

test('DD08 hand-ins keep every attempt, replay once and stay between student and teacher', opts, async () => {
  const { t, a, groupId, student, guardian } = await classroom();
  const { id: materialId } = await write(t.token, 201, '/classroom/materials', {
    title: 'Föy',
    text: 'Oku',
    type: 'photo',
    kind: 'resource',
    url: 'https://example.test',
    image: png,
  });
  await write(t.token, 201, '/classroom/assignments', { ...work, groupId, groupVersion: 0, materialId });
  const [item] = (await see(student, a.id)).homework;
  deepStrictEqual(item.resource, { title: 'Föy', text: 'Oku', url: 'https://example.test', hasImage: true });
  equal(item.groupName, undefined);
  const path = '/learning/homework/' + item.id;
  for (const actor of [student, guardian]) {
    equal((await call(actor.token, 200, path + '/resource')).image, png);
  }

  const other = await db.recipient.findFirstOrThrow({
    where: { workspaceId: t.areaId, studentId: { not: a.id } },
  });
  await write(student.token, 404, '/learning/homework/' + other.id, { version: 0, text: '' });
  await call(student.token, 404, '/learning/homework/' + other.id + '/resource');
  await write(guardian.token, 403, path, { version: 0, text: '' });
  await write(t.token, 403, path, { version: 0, text: '' });
  await write(student.token, 400, path, { version: 0, text: '', image: 'YWJjZGVm' });
  await write(student.token, 400, path, { version: 0, text: 'x'.repeat(1001) });

  const first = { key: randomUUID(), version: 0, text: 'İlk deneme', image: png };
  await Promise.all([first, first].map((body) => call(student.token, 201, path, body)));
  await call(student.token, 409, path, { ...first, text: 'Farklı' });
  await write(student.token, 409, path, { version: 1, text: 'Kontrol beklerken' });
  await write(t.token, 201, '/classroom/recipients/' + item.id, {
    version: 1,
    status: 'revise',
    feedback: 'Birimleri yaz',
    correct: 4,
    wrong: 1,
    blank: 0,
  });
  await write(student.token, 201, path, { version: 2, text: 'İkinci deneme' });

  const [mine] = (await see(student, a.id)).homework;
  equal(mine.status, 'submitted');
  deepStrictEqual(
    mine.history.map((e: any) => [e.version, e.text, e.hasImage, e.fromStudent, e.feedback]),
    [
      [3, 'İkinci deneme', false, true, ''],
      [2, '', false, false, 'Birimleri yaz'],
      [1, 'İlk deneme', true, true, ''],
    ],
  );
  const [theirs] = (await see(guardian, a.id)).homework;
  ok(!/deneme/.test(JSON.stringify(theirs)));
  equal(theirs.history.some((e: any) => e.hasImage), false);
  equal(theirs.history[1].feedback, 'Birimleri yaz');

  equal((await call(student.token, 200, path + '/image/1')).image, png);
  await call(student.token, 404, path + '/image/3');
  await call(guardian.token, 403, path + '/image/1');
  const board = await call(t.token, 200, '/classroom');
  const row = board.assignments[0].recipients.find((r: any) => r.id === item.id);
  deepStrictEqual(
    row.history.map((e: any) => [e.text, e.hasImage, e.image]),
    [
      ['İkinci deneme', false, undefined],
      ['', false, undefined],
      ['İlk deneme', true, undefined],
    ],
  );
  const teacherImage = '/classroom/recipients/' + item.id + '/image/';
  equal((await call(t.token, 200, teacherImage + '1')).image, png);
  await call(t.token, 404, teacherImage + '2');
  await call(t.token, 400, teacherImage + 'x');
  await call(student.token, 403, teacherImage + '1');
  await call((await teacher()).token, 404, teacherImage + '1');
  // The classmate's assignment did not move.
  equal((await db.recipient.findUniqueOrThrow({ where: { id: other.id } })).version, 0);
});

test('DD08 concurrent app and teacher hand-ins produce one attempt', opts, async () => {
  const { t, a, student } = await classroom();
  await write(t.token, 201, '/classroom/assignments', { ...work, dueAt: past, studentId: a.id });
  const [item] = (await see(student, a.id)).homework;
  equal(item.late, true);
  const send = (token: string, path: string, body: object) =>
    fetch(base + path, {
      method: 'POST',
      headers: { 'content-type': 'application/json', authorization: 'Bearer ' + token },
      body: JSON.stringify({ key: randomUUID(), version: 0, ...body }),
    }).then((r) => r.status);
  const results = await Promise.all([
    send(student.token, '/learning/homework/' + item.id, { text: '' }),
    send(student.token, '/learning/homework/' + item.id, { text: '' }),
    send(t.token, '/classroom/recipients/' + item.id, { status: 'submitted' }),
  ]);
  deepStrictEqual(results.sort(), [201, 409, 409]);
  equal(await db.workEntry.count({ where: { recipientId: item.id } }), 1);
});

test('DD08 a study plan is readable and writable only by the student account that wrote it', opts, async () => {
  const { t, a, b, student, guardian } = await classroom();
  await write(t.token, 201, '/classroom/assignments', { ...work, studentId: b.id });
  await write(t.token, 201, '/classroom/assignments', { ...work, studentId: a.id });
  const foreign = await db.recipient.findFirstOrThrow({ where: { studentId: b.id } });
  const [item] = (await see(student, a.id)).homework;
  const entry = { studentId: a.id, title: 'Tekrar yap', day: '2026-12-24' };
  await write(student.token, 404, '/learning/plan', { ...entry, recipientId: foreign.id });
  await write(student.token, 404, '/learning/plan', { ...entry, studentId: b.id });
  await write(student.token, 400, '/learning/plan', { ...entry, day: '2026-02-30' });
  await write(guardian.token, 403, '/learning/plan', entry);
  const body = { key: randomUUID(), ...entry, recipientId: item.id };
  const [{ id }] = await Promise.all([body, body].map((x) => call(student.token, 201, '/learning/plan', x)));
  const plan = async () => (await see(student, a.id)).plan;
  const saved = { id, title: 'Tekrar yap', day: '2026-12-24', done: false, recipientId: item.id };
  deepStrictEqual(await plan(), [saved]);
  ok(!JSON.stringify(await see(guardian, a.id)).includes('Tekrar yap'));
  ok(!JSON.stringify(await call(t.token, 200, '/classroom')).includes('Tekrar yap'));

  const path = '/learning/plan/' + id;
  await write(guardian.token, 403, path, { action: 'remove' });
  await write(t.token, 403, path, { action: 'remove' });
  await write(student.token, 201, path, { action: 'mark', done: true });
  equal((await plan())[0].done, true);

  // A later account linked to the same record does not inherit the plan.
  await db.invitation.updateMany({
    where: { studentId: a.id, role: 'student' },
    data: { revokedAt: new Date() },
  });
  await see(student, a.id, 404);
  await write(student.token, 404, path, { action: 'remove' });
  const next = await account();
  await link(next, a, 'student');
  deepStrictEqual((await see(next, a.id)).plan, []);
  await write(next.token, 404, path, { action: 'remove' });
  await db.invitation.updateMany({
    where: { studentId: a.id, acceptedById: next.userId },
    data: { revokedAt: new Date() },
  });
  await link(student, a, 'student');

  const removal = { key: randomUUID(), action: 'remove' };
  await call(student.token, 201, path, removal);
  await call(student.token, 201, path, removal);
  deepStrictEqual(await plan(), []);
});

test('DD08 a second child is separate and unlinking one keeps the other', opts, async () => {
  const { t, a, b, guardian, childLink } = await classroom();
  await link(guardian, b, 'guardian');
  await write(t.token, 201, '/classroom/assignments', { ...work, title: 'Ada ödevi', studentId: a.id });
  await write(t.token, 201, '/classroom/assignments', { ...work, title: 'Ece ödevi', studentId: b.id });
  equal((await call(guardian.token, 200, '/learning')).students.length, 2);
  const titles = async (id: string) => (await see(guardian, id)).homework.map((h: any) => h.title);
  deepStrictEqual(await titles(a.id), ['Ada ödevi']);
  deepStrictEqual(await titles(b.id), ['Ece ödevi']);
  await db.invitation.update({ where: { id: childLink.id }, data: { revokedAt: new Date() } });
  await see(guardian, a.id, 404);
  deepStrictEqual(await titles(b.id), ['Ece ödevi']);

  // The same account keeps its guardian link out of the student role.
  const both = await account();
  const c = await t.child('Can');
  await link(both, c, 'student');
  await link(both, b, 'guardian');
  await see(both, c.id, 404);
  equal((await see(both, b.id)).plan, undefined);
});

test('DD08 offered times reach only the requesting student', opts, async () => {
  const { t, a, student, guardian } = await classroom();
  const time = { startsAt: future, minutes: 60, zone: 'Europe/Istanbul' };
  const { id } = await write(student.token, 201, '/lessons/requests', { ...time, studentId: a.id });
  await write(t.token, 201, '/lessons/requests/' + id, {
    ...time,
    startsAt: '2099-01-05T11:00:00.000Z',
    action: 'propose',
  });
  const view = await see(student, a.id);
  deepStrictEqual(view.requests, [
    { id, startsAt: '2099-01-05T11:00:00.000Z', minutes: 60, status: 'proposed' },
  ]);
  deepStrictEqual(view.lessons, []);
  equal((await see(guardian, a.id)).requests, undefined);
  await write(student.token, 201, '/lessons/requests/' + id, { action: 'accept' });
  const after = await see(student, a.id);
  equal(after.lessons[0].startsAt, '2099-01-05T11:00:00.000Z');
  deepStrictEqual(after.requests, []);
});

const minute = 60000;
/** Moves the clock of an open session back instead of waiting. */
const rewind = (id: string, ms: number) =>
  db.focusSession.update({ where: { id }, data: { runningSince: new Date(Date.now() - ms) } });

test('DD08A a focus session linked to homework is measured by the server and recorded once', opts, async () => {
  const { t, a, b, student, guardian } = await classroom();
  await write(t.token, 201, '/classroom/assignments', { ...work, studentId: a.id });
  await write(t.token, 201, '/classroom/assignments', { ...work, studentId: b.id });
  const foreign = await db.recipient.findFirstOrThrow({ where: { studentId: b.id } });
  const [item] = (await see(student, a.id)).homework;
  const practice = async () => (await see(student, a.id)).practice;
  deepStrictEqual((await practice()).focusPlan, { minutes: 25, breakMinutes: 5, goal: 60 });

  const start = { studentId: a.id, minutes: 25, recipientId: item.id };
  await write(student.token, 404, '/learning/focus', { ...start, recipientId: foreign.id });
  await write(student.token, 404, '/learning/focus', { ...start, studentId: b.id });
  await write(student.token, 400, '/learning/focus', { ...start, minutes: 0 });
  await write(student.token, 400, '/learning/focus', { ...start, minutes: 181 });
  await write(guardian.token, 403, '/learning/focus', start);
  await write(t.token, 403, '/learning/focus', start);
  const body = { key: randomUUID(), ...start };
  const [{ id }, again] = await Promise.all([body, body].map((x) => call(student.token, 201, '/learning/focus', x)));
  equal(again.id, id);
  await write(student.token, 409, '/learning/focus', start);
  equal(await db.focusSession.count({ where: { studentId: a.id } }), 1);

  const path = '/learning/focus/' + id;
  await write(guardian.token, 403, path, { action: 'finish' });
  await write(student.token, 409, path, { action: 'resume' });
  await rewind(id, 10 * minute);
  await write(student.token, 201, path, { action: 'pause' });
  await write(student.token, 409, path, { action: 'pause' });
  let open = (await practice()).openFocus;
  deepStrictEqual([open.running, open.seconds, open.recipientId], [false, 600, item.id]);
  await write(student.token, 201, path, { action: 'resume' });
  // An app left closed overnight never adds more than the planned time.
  await rewind(id, 600 * minute);
  const finish = { key: randomUUID(), action: 'finish' };
  await Promise.all([
    call(student.token, 201, path, finish),
    call(student.token, 201, path, finish),
    write(student.token, 201, path, { action: 'finish' }),
  ]);
  await write(student.token, 201, path, { action: 'finish' });
  await write(student.token, 409, path, { action: 'resume' });
  const done = await practice();
  equal(done.openFocus, null);
  deepStrictEqual(
    done.focus.map((f: any) => [f.id, f.seconds, f.completed, f.recipientId]),
    [[id, 1500, true, item.id]],
  );
});

test('DD08A an early finish keeps the worked time and under a minute leaves nothing', opts, async () => {
  const { a, student } = await classroom();
  const start = async () =>
    (await write(student.token, 201, '/learning/focus', { studentId: a.id, minutes: 25 })).id as string;
  const early = await start();
  // The allowance for a late phone applies only to finishing.
  await rewind(early, 25 * minute - 4000);
  const near = (await see(student, a.id)).practice.openFocus.seconds;
  ok(near >= 1496 && near < 1500);
  await write(student.token, 201, '/learning/focus/' + early, { action: 'pause' });
  ok((await db.focusSession.findUniqueOrThrow({ where: { id: early } })).elapsedMs < 25 * minute);
  await db.focusSession.update({ where: { id: early }, data: { elapsedMs: 0 } });
  await write(student.token, 201, '/learning/focus/' + early, { action: 'resume' });
  await rewind(early, 7 * minute);
  await write(student.token, 201, '/learning/focus/' + early, { action: 'finish' });
  const short = await start();
  const cancel = { key: randomUUID(), action: 'finish' };
  await call(student.token, 201, '/learning/focus/' + short, cancel);
  await call(student.token, 201, '/learning/focus/' + short, cancel);
  const { focus, openFocus } = (await see(student, a.id)).practice;
  equal(openFocus, null);
  deepStrictEqual(
    focus.map((f: any) => [f.seconds, f.completed]),
    [[420, false]],
  );
  const plan = { studentId: a.id, minutes: 50, breakMinutes: 10, goal: 45 };
  await write(student.token, 201, '/learning/focus/plan', { ...plan, goal: 60 });
  await write(student.token, 201, '/learning/focus/plan', plan);
  await write(student.token, 400, '/learning/focus/plan', { ...plan, goal: 0 });
  const { studentId: _, ...stored } = plan;
  deepStrictEqual((await see(student, a.id)).practice.focusPlan, stored);
});

test('DD08A mistakes, exams and focus stay with the account that wrote them', opts, async () => {
  const { t, a, b, student, guardian } = await classroom();
  const mistake = { studentId: a.id, title: 'Gizli soru', text: 'İşaret hatası', image: png };
  const exam = {
    studentId: a.id, title: 'Gizli deneme', day: '2026-12-24', correct: 30, wrong: 6, blank: 4, penalty: 3,
  };
  for (const [path, body] of [
    ['/learning/mistakes', mistake],
    ['/learning/exams', exam],
    ['/learning/focus/plan', { studentId: a.id, minutes: 25, breakMinutes: 5, goal: 60 }],
  ] as const) {
    await write(guardian.token, 403, path, body);
    await write(t.token, 403, path, body);
    await write(student.token, 404, path, { ...body, studentId: b.id });
  }
  await write(student.token, 400, '/learning/mistakes', { ...mistake, image: 'YWJjZGVm' });
  await write(student.token, 400, '/learning/exams', { ...exam, penalty: 2 });
  await write(student.token, 400, '/learning/exams', { ...exam, correct: 0, wrong: 0, blank: 0 });
  const once = { key: randomUUID(), ...mistake };
  const [{ id }] = await Promise.all([once, once].map((x) => call(student.token, 201, '/learning/mistakes', x)));
  const { id: examId } = await write(student.token, 201, '/learning/exams', exam);
  await write(student.token, 201, '/learning/focus', { studentId: a.id, minutes: 25 });
  const own = async () => (await see(student, a.id)).practice;
  const first = await own();
  equal(first.mistakes.length, 1);
  deepStrictEqual([first.mistakes[0].title, first.mistakes[0].hasImage, first.mistakes[0].solved], ['Gizli soru', true, false]);
  const { studentId: _, ...result } = exam;
  deepStrictEqual(first.exams, [{ id: examId, ...result }]);

  const path = '/learning/mistakes/' + id;
  equal((await call(student.token, 200, path + '/image')).image, png);
  await call(guardian.token, 403, path + '/image');
  await call(t.token, 403, path + '/image');
  equal((await see(guardian, a.id)).practice, undefined);
  for (const route of ['/classroom', '/students/' + a.id]) {
    ok(!/Gizli (soru|deneme)|focus|practice/.test(JSON.stringify(await call(t.token, 200, route))));
  }
  await write(student.token, 201, path, { action: 'mark', solved: true });
  equal((await own()).mistakes[0].solved, true);

  // A later account linked to the same record inherits nothing.
  await db.invitation.updateMany({ where: { studentId: a.id, role: 'student' }, data: { revokedAt: new Date() } });
  await write(student.token, 404, path, { action: 'remove' });
  await call(student.token, 404, path + '/image');
  await call(student.token, 404, '/learning/mistakes', once);
  const next = await account();
  await link(next, a, 'student');
  const theirs = (await see(next, a.id)).practice;
  deepStrictEqual([theirs.mistakes, theirs.exams, theirs.focus, theirs.openFocus], [[], [], [], null]);
  await write(next.token, 404, path, { action: 'remove' });
  await call(next.token, 404, path + '/image');
  await write(next.token, 404, '/learning/exams/' + examId, { action: 'remove' });
  await db.invitation.updateMany({ where: { acceptedById: next.userId }, data: { revokedAt: new Date() } });
  await link(student, a, 'student');

  for (const target of [path, '/learning/exams/' + examId]) {
    const removal = { key: randomUUID(), action: 'remove' };
    await call(student.token, 201, target, removal);
    await call(student.token, 201, target, removal);
  }
  const last = await own();
  deepStrictEqual([last.mistakes, last.exams], [[], []]);
});

test('DD10C the exported record equals the guardian view and private remarks stay apart', opts, async () => {
  const { t, a, b, groupId, student, guardian } = await classroom();
  const { id: lessonId } = await write(t.token, 201, '/lessons', {
    groupId, groupVersion: 0, startsAt: past, zone: 'Europe/Istanbul', minutes: 60, location: 'Sınıf',
    online: false, count: 1, intervalWeeks: 1, pricing: 'fixed', rate: 98765,
  });
  const detail = await call(t.token, 200, '/lessons/' + lessonId);
  const own = await db.lesson.findFirstOrThrow({ where: { meetingId: lessonId, studentId: a.id } });
  for (const visibility of ['private', 'student', 'guardian', 'both']) {
    await write(t.token, 201, '/lessons/' + own.id + '/notes', { text: 'not-' + visibility, visibility });
  }
  await write(t.token, 201, '/lessons/' + lessonId + '/attendance', {
    topic: 'Kuvvet',
    seconds: 3600,
    participants: detail.participants.map((p: any) => ({
      id: p.id,
      version: p.version,
      attended: true,
      evaluation: p.id === own.id ? 'Gizli Ada' : 'Gizli Ece',
      goal: p.id === own.id ? 'Tekrar' : 'Ece hedefi',
    })),
  });
  await write(t.token, 201, '/classroom/assignments', { ...work, studentId: a.id });
  const [item] = (await see(student, a.id)).homework;
  await write(student.token, 201, '/learning/homework/' + item.id, { version: 0, text: 'Teslim metni', image: png });

  const path = '/reports/students/' + a.id;
  const report = reportContract.parse(await call(t.token, 200, path));
  // One source: the PDF of either side can only hold what the guardian reads.
  deepStrictEqual(report.record, await see(guardian, a.id));
  const text = JSON.stringify(report.record);
  ok(/not-guardian/.test(text) && /not-both/.test(text));
  ok(!/Gizli|Tekrar|Ece|98765|not-private|not-student|Teslim metni/.test(text));
  deepStrictEqual(
    report.remarks.map((r) => [r.lessonId, r.evaluation, r.goal]),
    [[own.id, 'Gizli Ada', 'Tekrar']],
  );
  ok(!/Ece|98765|rate|amount/.test(JSON.stringify(report)));

  for (const actor of [student, guardian]) await call(actor.token, 403, path);
  const other = await teacher();
  await call(other.token, 404, path);
  await call(t.token, 404, '/reports/students/' + randomUUID());
  await call(t.token, 400, '/reports/students/x');
  equal((await call(t.token, 200, '/reports/students/' + b.id)).record.student.fullName, 'Ece');
});

test('DD10C the teacher reads only weekly focus totals of the account linked now', opts, async () => {
  const { t, a, b, student } = await classroom();
  const read = async (id = a.id) =>
    reportContract.parse(await call(t.token, 200, '/reports/students/' + id));
  equal((await read(b.id)).focus, null);
  deepStrictEqual((await read()).focus, []);
  const session = (startedAt: string, minutes: number, ended = true) =>
    db.focusSession.create({
      data: {
        workspaceId: t.areaId, studentId: a.id, userId: student.userId, minutes: 180,
        startedAt: new Date(startedAt), elapsedMs: minutes * minute, endedAt: ended ? new Date(startedAt) : null,
      },
    });
  // 21:00 UTC is already the next day in Istanbul.
  await session('2026-11-30T20:59:00Z', 10);
  await session('2026-11-30T21:00:00Z', 20);
  await session('2026-12-07T10:00:00Z', 5);
  await session('2026-12-07T21:00:00Z', 40);
  await session('2026-12-08T10:00:00Z', 50, false);
  await write(student.token, 201, '/learning/mistakes', { studentId: a.id, title: 'Gizli soru', text: '' });
  const report = await read();
  deepStrictEqual(report.focus, [
    { month: '2026-12', weeks: [1500, 2400, 0, 0, 0] },
    { month: '2026-11', weeks: [0, 0, 0, 0, 600] },
  ]);
  ok(!/Gizli|mistake|practice|badge/.test(JSON.stringify(report)));
  await db.invitation.updateMany({ where: { studentId: a.id, role: 'student' }, data: { revokedAt: new Date() } });
  equal((await read()).focus, null);
  const next = await account();
  await link(next, a, 'student');
  deepStrictEqual((await read()).focus, []);
});
