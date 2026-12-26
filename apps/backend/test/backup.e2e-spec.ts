import { Decrypter, Encrypter } from 'age-encryption';
import { deepStrictEqual, equal, ok, rejects } from 'node:assert/strict';
import { randomBytes, randomUUID } from 'node:crypto';
import { mkdtemp, readdir, readFile, rm, stat, writeFile } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { after, before, test } from 'node:test';
import { Database } from '../src/auth/database';
import { digest, secret } from '../src/auth/session';
import { createApp } from '../src/create-app';
import { createBackup, createIdentity, restoreBackup } from '../src/operations/backup';

// Needs pg_dump and pg_restore 17, or DD_PG_CONTAINER with the test database.
const url = process.env.DD_TEST_DATABASE_URL;
const opts = { skip: !url && 'Set DD_TEST_DATABASE_URL for isolated PostgreSQL tests' };
const created: string[] = [];
let db: Database;
let directory: string;
let recipient: string;
let identity: string;

before(async () => {
  if (!url) return;
  const target = new URL(url);
  if (target.hostname !== '127.0.0.1' || target.pathname !== '/dd_test' || target.search) {
    throw new Error('Expected isolated local dd_test database');
  }
  process.env.DATABASE_URL = url;
  process.env.NODE_ENV = 'test';
  db = new Database();
  directory = await mkdtemp(join(tmpdir(), 'dd-backup-'));
  recipient = await createIdentity(join(directory, 'identity.txt'));
  identity = await readFile(join(directory, 'identity.txt'), 'utf8');
});
after(async () => {
  if (!url) return;
  for (const name of created) await db.$executeRawUnsafe(`DROP DATABASE "${name}" WITH (FORCE)`);
  await db.$disconnect();
  await rm(directory, { recursive: true });
});

async function emptyDatabase() {
  const name = 'dd_restore_' + randomBytes(6).toString('hex');
  await db.$executeRawUnsafe(`CREATE DATABASE "${name}" TEMPLATE template0`);
  created.push(name);
  const target = new URL(url!);
  target.pathname = '/' + name;
  return target.href;
}

/** A teacher with a student and a completed lesson, readable through the API. */
async function teacher() {
  const token = secret();
  const user = await db.user.create({ data: { email: randomUUID() + '@example.test', passwordHash: 'unused' } });
  const area = await db.workspace.create({ data: { name: 'Örnek alan', ownerId: user.id } });
  const membership = await db.membership.create({
    data: { workspaceId: area.id, userId: user.id, roles: { create: { role: 'teacher' } } },
  });
  await db.session.create({
    data: { userId: user.id, digest: digest(token), membershipId: membership.id, role: 'teacher' },
  });
  const student = await db.student.create({
    data: {
      workspaceId: area.id,
      requestId: secret(16),
      fullName: 'Örnek Işık',
      searchName: 'ornek isik',
      subject: 'Geometri',
    },
  });
  const lesson = await db.lesson.create({
    data: {
      workspaceId: area.id,
      studentId: student.id,
      startsAt: new Date('2026-12-20T09:00:00.123Z'),
      endsAt: new Date('2026-12-20T10:00:00Z'),
      zone: 'Europe/Istanbul',
      location: '',
      online: true,
      pricing: 'free',
      rate: 0,
    },
  });
  return { token, student, lesson, user };
}

const lessonOf = (client: Database, id: string) =>
  client.lesson.findUniqueOrThrow({ where: { id }, include: { student: true } });

test('a restored backup holds the same records and relations', opts, async () => {
  const [a, b] = [await teacher(), await teacher()];
  const admin = await db.admin.create({
    data: { email: randomUUID() + '@example.test', passwordHash: 'unused', totpSecret: 'unused' },
  });
  await db.auditEvent.create({ data: { action: 'login', adminId: admin.id } });
  const { file, manifest } = await createBackup(db, { url: url!, directory, recipient });

  equal((await stat(file)).mode & 0o777, 0o600);
  const bytes = await readFile(file);
  for (const text of ['Örnek Işık', 'PGDMP', a.user.email]) ok(!bytes.includes(text), text);
  ok(manifest.tables.Student.rows >= 2 && manifest.tables.Lesson.rows >= 2);

  // Written after the backup, so the restored copy must not have it.
  const late = await teacher();
  const target = await emptyDatabase();
  deepStrictEqual(await restoreBackup({ file, identity, url: target }), manifest);

  process.env.DATABASE_URL = target;
  const app = await createApp();
  try {
    const copy = app.get(Database);
    equal(await copy.student.count(), manifest.tables.Student.rows);
    equal(await copy.lesson.count(), manifest.tables.Lesson.rows);
    const restored = await lessonOf(copy, a.lesson.id);
    deepStrictEqual(restored, await lessonOf(db, a.lesson.id));
    equal(restored.student.id, a.student.id);
    equal(await copy.student.findUnique({ where: { id: late.student.id } }), null);

    await app.listen(0, '127.0.0.1');
    const base = (await app.getUrl()) + '/api/v1';
    const get = (token: string, path: string) =>
      fetch(base + path, { headers: { authorization: 'Bearer ' + token } });
    const profile = await get(a.token, '/students/' + a.student.id);
    equal(profile.status, 200);
    equal(((await profile.json()) as { fullName: string }).fullName, 'Örnek Işık');
    equal((await get(a.token, '/lessons/' + a.lesson.id)).status, 200);
    equal((await get(b.token, '/students/' + a.student.id)).status, 404);
    equal((await get(late.token, '/students')).status, 401);

    // Constraints, the trigger and the sequences came along.
    await rejects(copy.student.delete({ where: { id: a.student.id } }));
    const last = await copy.auditEvent.findFirstOrThrow({ orderBy: { seq: 'desc' } });
    await rejects(copy.auditEvent.delete({ where: { seq: last.seq } }));
    const next = await copy.auditEvent.create({ data: { action: 'login', adminId: admin.id } });
    ok(next.seq > last.seq);
  } finally {
    await app.close();
    process.env.DATABASE_URL = url;
  }
});

test('a database that holds anything is never written', opts, async () => {
  const { file } = await createBackup(db, { url: url!, directory, recipient, now: new Date('2027-01-01') });
  const students = await db.student.count();
  await rejects(restoreBackup({ file, identity, url: url! }), /boş değil/);
  ok((await db.student.count()) >= students);
});

test('a cut, changed or foreign file leaves the target empty', opts, async () => {
  // Random text does not compress, so the file has several 64 KiB blocks.
  const owner = await db.user.create({ data: { email: randomUUID() + '@example.test', passwordHash: 'unused' } });
  await db.workspace.create({ data: { name: randomBytes(150_000).toString('base64'), ownerId: owner.id } });
  const { file } = await createBackup(db, { url: url!, directory, recipient, now: new Date('2027-01-02') });
  const bytes = await readFile(file);
  const target = await emptyDatabase();
  const broken = join(directory, 'broken');
  const refused = (key = identity) =>
    rejects(restoreBackup({ file: broken, identity: key, url: target }), /Yedek açılamadı/);
  // Cut exactly between two blocks, then one byte is missing, then one bit differs.
  const start = bytes.indexOf('\n', bytes.indexOf('\n---') + 1) + 1 + 16;
  const block = 65_536 + 16;
  ok(bytes.length > start + 2 * block);
  await writeFile(broken, bytes.subarray(0, start + block * Math.floor((bytes.length - start - 1) / block)));
  await refused();
  await writeFile(broken, bytes.subarray(0, -1));
  await refused();
  const changed = Buffer.from(bytes);
  changed[changed.length - 1] ^= 1;
  await writeFile(broken, changed);
  await refused();
  await writeFile(broken, bytes);
  await createIdentity(join(directory, 'other.txt'));
  await refused(await readFile(join(directory, 'other.txt'), 'utf8'));
  // Nothing was written, so the intact file still restores.
  await restoreBackup({ file: broken, identity, url: target });
});

test('a difference between the backup and the restored tables is reported', opts, async () => {
  const { file } = await createBackup(db, { url: url!, directory, recipient, now: new Date('2027-01-03') });
  const decrypter = new Decrypter();
  decrypter.addIdentity(identity.split('\n')[1]);
  const plain = Buffer.from(await decrypter.decrypt(await readFile(file)));
  const end = plain.indexOf('\n');
  const manifest = JSON.parse(plain.subarray(0, end).toString());
  manifest.tables.Student.rows += 1;
  manifest.tables.Lesson.hash += '1';
  const encrypter = new Encrypter();
  encrypter.addRecipient(recipient);
  const changed = join(directory, 'changed');
  await writeFile(
    changed,
    await encrypter.encrypt(Buffer.concat([Buffer.from(JSON.stringify(manifest)), plain.subarray(end)])),
  );
  const target = await emptyDatabase();
  await rejects(restoreBackup({ file: changed, identity, url: target }), /aynı değil: Lesson, Student/);
});

test('a failed backup leaves no file and keeps the old ones', opts, async () => {
  const folder = await mkdtemp(join(directory, 'failed-'));
  await writeFile(join(folder, 'dd-20200101T000000Z.age'), 'old');
  const wrong = new URL(url!);
  wrong.pathname = '/dd_missing';
  await rejects(createBackup(db, { url: wrong.href, directory: folder, recipient }), (error: Error) => {
    ok(/pg_dump/.test(error.message));
    ok(!error.message.includes(wrong.password));
    return true;
  });
  await rejects(createBackup(db, { url: url!, directory: folder, recipient: 'age1x' }), /DD_BACKUP_RECIPIENT/);
  deepStrictEqual(await readdir(folder), ['dd-20200101T000000Z.age']);
});

test('backups are kept for 30 days and other files stay', opts, async () => {
  const folder = await mkdtemp(join(directory, 'kept-'));
  const names = [
    'dd-20270101T235959Z.age',
    'dd-20270101T000000Z.age.partial',
    'dd-20270102T000000Z.age',
    'dd-20270101T000000Z.age.txt',
    'notes.txt',
  ];
  for (const name of names) await writeFile(join(folder, name), '');
  const now = new Date('2027-01-31T03:00:00Z');
  const { removed } = await createBackup(db, { url: url!, directory: folder, recipient, now });
  deepStrictEqual(removed, ['dd-20270101T000000Z.age.partial', 'dd-20270101T235959Z.age']);
  deepStrictEqual((await readdir(folder)).sort(), [
    'dd-20270101T000000Z.age.txt',
    'dd-20270102T000000Z.age',
    'dd-20270131T030000Z.age',
    'notes.txt',
  ]);
});
