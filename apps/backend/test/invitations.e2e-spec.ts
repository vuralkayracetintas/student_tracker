import { deepStrictEqual, equal, notEqual } from 'node:assert/strict';
import { randomUUID } from 'node:crypto';
import { afterEach, beforeEach, test } from 'node:test';
import { lockArea } from '../src/invitations/access';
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
afterEach(async () => { await app?.close(); });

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
  return { token, email: user.email, userId: user.id, workspaceId: workspace.id, key, membershipId };
}

async function user() {
  const token = secret();
  const row = await db.user.create({ data: { email: randomUUID() + '@example.test', passwordHash: 'unused' } });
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
  const result = res.status === 204 ? null : await res.json() as any;
  return status === null ? res.status : result;
}

async function child(token: string, fullName = 'Örnek Işık') {
  const { id } = await request(token, 201, '/students', { fullName, subject: 'Fen', goal: 'Özel hedef' });
  const path = '/students/' + id + '/invitations';
  return {
    path, id,
    issue: (email: string, role = 'guardian', status = 201) => request(token, status, path, { email, role }),
    revoke: (invitationId: string, linked = false) => request(token, 204, path + '/' + invitationId + '/revoke', { linked }),
  };
}
const preview = '/invitations/preview';
const accept = '/invitations/accept';
const me = (token: string) => request(token, 200, '/me');
async function select(token: string, role: string) {
  const membershipId = (await me(token)).memberships[0].id;
  await request(token, 200, '/me/context', { membershipId, role });
  return membershipId;
}

test('owner boundary, no teacher elevation, private preview and concurrent single use', opts, async () => {
  const a = await teacher(), b = await teacher(), u = await user();
  const c = await child(a.token);
  const input = { role: 'student', email: u.email };
  await request('', 401, c.path, input);
  await request(b.token, 404, c.path, input);
  await request(b.token, 404, c.path);
  await request(u.token, 403, c.path, input);
  await request(a.token, 400, c.path, { ...input, workspaceId: b.workspaceId });
  await c.issue(a.email, 'guardian', 409);
  await c.issue(u.email, 'teacher', 400);
  const { code, invitation } = await c.issue(u.email.toUpperCase(), 'student');
  const row = await db.invitation.findUniqueOrThrow({ where: { id: invitation.id } });
  equal(row.codeDigest, digest(code));
  equal(row.expiresAt.getTime() - row.createdAt.getTime(), 86_400_000);
  deepStrictEqual(await request(a.token, 200, c.path), { items: [invitation] });
  deepStrictEqual(Object.keys(invitation).sort(), ['email','expiresAt','id','linked','role']);
  await request(b.token, 404, c.path + '/' + invitation.id + '/revoke', { linked: false });
  await request(u.token, 400, accept, { code, role: 'teacher' });
  await request(u.token, 400, accept, { code, role: 'guardian' });
  deepStrictEqual(await request(b.token, 404, preview, { code }), await request(b.token, 404, accept, { code }));
  deepStrictEqual(await request(u.token, 200, preview, { code }), { workspace: 'Test', role: 'student' });
  deepStrictEqual((await me(u.token)).memberships, []);
  const attempts = await Promise.all([1,2].map(() => request(u.token, null, accept, { code })));
  deepStrictEqual(attempts.sort(), [204,404]);
  await request(u.token, 404, preview, { code });
  deepStrictEqual((await me(u.token)).linkedStudents, []);
  const membershipId = await select(u.token, 'student');
  for (const role of ['teacher','guardian']) await request(u.token, 403, '/me/context', { membershipId, role });
  deepStrictEqual((await me(u.token)).linkedStudents, [{ fullName: 'Örnek Işık', subject: 'Fen' }]);
  await request(u.token, 403, '/students/' + c.id);
  await request(u.token, 403, c.path);
  await c.issue(b.email, 'student', 409);
  await c.issue(u.email, 'guardian', 409);
});

test('cancel, reissue, expiry, inactive context and stale previews do not consume a valid code', opts, async () => {
  const a = await teacher(), u = await user();
  const c = await child(a.token);
  const original = await c.issue(u.email);
  const replacement = await c.issue(u.email);
  notEqual(original.code, replacement.code);
  await request(u.token, 404, accept, { code: original.code });
  await request(u.token, 200, preview, { code: replacement.code });
  await c.revoke(replacement.invitation.id);
  await request(u.token, 404, accept, { code: replacement.code });
  const { invitation, code } = await c.issue(u.email);
  await db.workspace.update({ where: { id: a.workspaceId }, data: { active: false } });
  await request(u.token, 404, accept, { code });
  await request(a.token, 403, c.path);
  await db.workspace.update({ where: { id: a.workspaceId }, data: { active: true } });
  await db.invitation.update({ where: { id: invitation.id }, data: { expiresAt: new Date(0) } });
  await request(u.token, 404, preview, { code });
  await request(u.token, 404, accept, { code });
  deepStrictEqual(await request(a.token, 200, c.path), { items: [] });
  deepStrictEqual((await me(u.token)).memberships, []);
});

test('multiple guardians and children, cross-profile revoke and last link cleanup', opts, async () => {
  const a = await teacher(), u = await user(), v = await user();
  const c = await child(a.token), d = await child(a.token, 'Deneme Ada');
  const first = await c.issue(u.email);
  const second = await d.issue(u.email);
  const other = await c.issue(v.email);
  await Promise.all([first, second].map(({ code }) => request(u.token, 204, accept, { code })));
  await request(v.token, 204, accept, { code: other.code });
  const membershipId = await select(u.token, 'guardian');
  const anotherDevice = secret();
  await db.session.create({ data: {
    userId: u.userId, digest: digest(anotherDevice), membershipId, role: 'guardian',
  } });
  await select(v.token,'guardian');
  equal((await me(u.token)).linkedStudents.length, 2);
  await request(a.token, 404, d.path + '/' + first.invitation.id + '/revoke', { linked: true });
  await request(a.token, 404, c.path + '/' + first.invitation.id + '/revoke', { linked: false });
  await c.revoke(first.invitation.id, true);
  deepStrictEqual((await me(u.token)).linkedStudents, [{ fullName: 'Deneme Ada', subject: 'Fen' }]);
  equal((await me(anotherDevice)).linkedStudents.length, 1);
  await d.revoke(second.invitation.id, true);
  const cleared = await me(anotherDevice);
  equal(cleared.context, null);
  deepStrictEqual(cleared.linkedStudents, []);
  const result = await me(u.token);
  equal(result.context, null);
  deepStrictEqual(result.linkedStudents, []);
  await request(u.token, 403, '/me/context', { membershipId, role: 'guardian' });
  equal((await me(v.token)).linkedStudents.length, 1);
});

test('teacher elsewhere retains their selected area and never gains teacher in invited area', opts, async () => {
  const a = await teacher(), b = await teacher();
  const c = await child(a.token);
  const { code } = await c.issue(b.email);
  await request(b.token, 204, accept, { code });
  const account = await me(b.token);
  equal(account.context.membershipId, b.membershipId);
  deepStrictEqual(account.linkedStudents, []);
  const linked = account.memberships.find((m: {id:string}) => m.id !== b.membershipId);
  deepStrictEqual(linked.roles, ['guardian']);
  await request(b.token, 403, '/me/context', { membershipId: linked.id, role: 'teacher' });
});

test('inactive membership cannot return via a code, role-only accounts see no children', opts, async () => {
  const a = await teacher(), u = await user();
  const c = await child(a.token);
  const { code } = await c.issue(u.email);
  const membership = await db.membership.create({
    data: { workspaceId: a.workspaceId, userId: u.userId, roles: { create: { role: 'guardian' } } },
  });
  await select(u.token, 'guardian');
  deepStrictEqual((await me(u.token)).linkedStudents, []);
  await db.membership.update({ where: { id: membership.id }, data: { active: false } });
  await request(u.token, 404, preview, { code });
  await request(u.token, 404, accept, { code });
  equal((await me(u.token)).context, null);
  await db.session.update({ where: { digest: digest(u.token) }, data: { revokedAt: new Date() } });
  await request(u.token, 401, accept, { code });
});

test('role-specific children in the same area and surviving roles on removal', opts, async () => {
  const a = await teacher(), u = await user();
  const c = await child(a.token), d = await child(a.token, 'Başka öğrenci');
  const one = await c.issue(u.email, 'student');
  const two = await d.issue(u.email);
  await request(u.token, 204, accept, { code: one.code });
  await request(u.token, 204, accept, { code: two.code });
  await select(u.token, 'student');
  deepStrictEqual((await me(u.token)).linkedStudents, [{ fullName: 'Örnek Işık', subject: 'Fen' }]);
  await select(u.token, 'guardian');
  await c.revoke(one.invitation.id, true);
  const account = await me(u.token);
  equal(account.context.role, 'guardian');
  deepStrictEqual(account.memberships[0].roles, ['guardian']);
  deepStrictEqual(account.linkedStudents, [{ fullName: 'Başka öğrenci', subject: 'Fen' }]);
});

test('simultaneous replacement and last-link removal preserve the valid membership', opts, async () => {
  const a = await teacher(), u = await user();
  const first = await child(a.token), next = await child(a.token, 'İkinci öğrenci');
  const old = await first.issue(u.email);
  await request(u.token, 204, accept, { code: old.code });
  await select(u.token, 'guardian');
  const { code } = await next.issue(u.email);
  await Promise.all([
    first.revoke(old.invitation.id, true),
    request(u.token, 204, accept, { code }),
  ]);
  await select(u.token, 'guardian');
  deepStrictEqual((await me(u.token)).linkedStudents, [{ fullName: 'İkinci öğrenci', subject: 'Fen' }]);
});

test('one pupil per record and no role swap while the original code is pending', opts, async () => {
  const a = await teacher(), pupil = await user(), other = await user();
  const c = await child(a.token);
  const { code, invitation } = await c.issue(pupil.email, 'student');
  await c.issue(pupil.email, 'guardian', 409);
  await c.issue(other.email, 'student', 409);
  await request(pupil.token, 204, accept, { code });
  await select(pupil.token, 'student');
  // The 24-hour deadline applies to redemption, never to an existing link.
  await db.invitation.update({ where: { id: invitation.id }, data: { expiresAt: new Date(0) } });
  equal((await me(pupil.token)).linkedStudents.length, 1);
  await c.issue(other.email, 'student', 409);
  await c.revoke(invitation.id, true);
  await c.issue(other.email, 'student');
  deepStrictEqual((await me(pupil.token)).linkedStudents, []);
});

test('invitation lock permits a concurrent student insert in the same area', opts, async t => {
  const a = await teacher();
  // Hold the actual invitation lock until the other connection has committed.
  await db.$transaction(async writer => {
    await lockArea(writer, a.workspaceId);
    const start = performance.now();
    await db.$transaction(async other => {
      await other.$executeRaw`SET LOCAL lock_timeout = '1s'`;
      await other.student.create({ data: {
        workspaceId: a.workspaceId, requestId: secret(16),
        fullName: 'Deneme', searchName: 'deneme', subject: 'Fen',
      } });
    });
    t.diagnostic('Concurrent insert: ' + Math.round(performance.now() - start) + ' ms');
  });
  equal(await db.student.count({ where: { workspaceId: a.workspaceId } }), 1);
});

// Cover both serial orders independently of which request wins the race below.
test('acceptance first prevents reissue and preserves the link', opts, async () => {
  const a = await teacher(), u = await user();
  const c = await child(a.token);
  const { code, invitation } = await c.issue(u.email);
  await request(u.token, 204, accept, { code });
  await c.issue(u.email, 'guardian', 409);
  const { items } = await request(a.token, 200, c.path);
  deepStrictEqual(items, [{ ...invitation, linked: true }]);
  await request(u.token, 404, accept, { code });
});

test('reissue first allows only the replacement code to link the account', opts, async () => {
  const a = await teacher(), u = await user();
  const c = await child(a.token);
  const first = await c.issue(u.email);
  const replacement = await c.issue(u.email);
  await request(u.token, 404, accept, { code: first.code });
  deepStrictEqual((await me(u.token)).memberships, []);
  await request(u.token, 204, accept, { code: replacement.code });
  const { items } = await request(a.token, 200, c.path);
  deepStrictEqual(items, [{ ...replacement.invitation, linked: true }]);
});

test('reissue racing acceptance leaves one usable code or one link, never both', opts, async () => {
  const a = await teacher(), u = await user();
  const c = await child(a.token);
  const { code } = await c.issue(u.email);
  const statuses = await Promise.all([
    request(u.token, null, accept, { code }),
    request(a.token, null, c.path, { role: 'guardian', email: u.email }),
  ]);
  const { items } = await request(a.token, 200, c.path);
  equal(items.length, 1);
  deepStrictEqual(statuses, items[0].linked ? [204, 409] : [404, 201]);
  await request(u.token, 404, accept, { code });
});

test('inactive recipient cannot preview or consume an invitation', opts, async () => {
  const a = await teacher(), u = await user();
  const c = await child(a.token);
  const { code } = await c.issue(u.email);
  await db.user.update({ where: { id: u.userId }, data: { active: false } });
  await request(u.token, 401, preview, { code });
  await request(u.token, 401, accept, { code });
  equal((await request(a.token, 200, c.path)).items[0].linked, false);
});

test('code preview is rate limited without consuming the invitation', opts, async () => {
  const a = await teacher(), u = await user();
  const c = await child(a.token);
  const { code } = await c.issue(u.email);
  const statuses = [];
  for (let i = 0; i < 21; i++) {
    statuses.push(await request(u.token, null, preview, { code }));
  }
  deepStrictEqual(statuses.slice(0, 20), Array(20).fill(200));
  equal(statuses.at(-1), 429);
  deepStrictEqual((await me(u.token)).memberships, []);
});
