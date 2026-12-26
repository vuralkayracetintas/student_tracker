import { Prisma, PrismaClient } from '@prisma/client';
import { PrismaPg } from '@prisma/adapter-pg';
import { Decrypter, Encrypter, generateX25519Identity, identityToRecipient } from 'age-encryption';
import { createReadStream, createWriteStream } from 'node:fs';
import { readdir, rename, rm, writeFile } from 'node:fs/promises';
import { join } from 'node:path';
import { Readable } from 'node:stream';
import { pipeline } from 'node:stream/promises';
import { ReadableStream } from 'node:stream/web';
import { z } from 'zod';
import { databaseName, pgTool } from './pg-tool';

export const retentionDays = 30;
const hours = 3_600_000;

// The first line of the encrypted content. The pg_dump archive follows it.
const manifestSchema = z.strictObject({
  format: z.literal(1),
  createdAt: z.iso.datetime(),
  tables: z.record(z.string(), z.strictObject({ rows: z.int().min(0), hash: z.string() })),
});
export type Manifest = z.output<typeof manifestSchema>;

/** Creates the key pair. Only the public half belongs on the server. */
export async function createIdentity(file: string) {
  const identity = await generateX25519Identity();
  const recipient = await identityToRecipient(identity);
  await writeFile(file, `# public key: ${recipient}\n${identity}\n`, { mode: 0o600, flag: 'wx' });
  return recipient;
}

/** Row count and an order independent fingerprint of every table. */
async function contents(tx: Prisma.TransactionClient): Promise<Manifest['tables']> {
  // The text form of a row depends on these.
  await tx.$executeRaw`SELECT set_config('TimeZone', 'UTC', true), set_config('DateStyle', 'ISO, YMD', true)`;
  const names = await tx.$queryRaw<{ name: string; quoted: string }[]>`
    SELECT tablename::text AS name, format('%I.%I', schemaname, tablename) AS quoted
    FROM pg_tables WHERE schemaname = 'public' ORDER BY tablename`;
  const tables: Manifest['tables'] = {};
  for (const { name, quoted } of names) {
    const [row] = await tx.$queryRaw<{ rows: number; hash: string }[]>`
      SELECT count(*)::float8 AS rows,
        coalesce(sum(('x' || left(md5(t::text), 16))::bit(64)::bigint::numeric), 0)::text AS hash
      FROM ${Prisma.raw(quoted)} t`;
    tables[name] = row;
  }
  return tables;
}

const snapshot = {
  isolationLevel: Prisma.TransactionIsolationLevel.RepeatableRead,
  timeout: 6 * hours,
};

/**
 * Writes one encrypted backup and removes the expired ones. The counts and the
 * dump read the same snapshot, so writes during the backup do not matter.
 * Nothing is stored unencrypted, and an unfinished file never gets its name.
 */
export async function createBackup(
  db: PrismaClient,
  options: { url: string; directory: string; recipient: string; now?: Date },
) {
  const { url, directory, recipient, now = new Date() } = options;
  const encrypter = new Encrypter();
  try {
    encrypter.addRecipient(recipient);
  } catch {
    throw new Error('DD_BACKUP_RECIPIENT geçerli bir açık anahtar değil.');
  }
  const stamp = now.toISOString().replace(/[-:]|\.\d+/g, '');
  const file = join(directory, `dd-${stamp}.age`);
  const partial = file + '.partial';
  const manifest = await db.$transaction(async (tx) => {
    const tables = await contents(tx);
    const [{ id }] = await tx.$queryRaw<{ id: string }[]>`SELECT pg_export_snapshot() AS id`;
    const result: Manifest = { format: 1, createdAt: now.toISOString(), tables };
    const output = createWriteStream(partial, { flags: 'wx', mode: 0o600, flush: true });
    await new Promise((resolve, reject) => output.once('open', resolve).once('error', reject));
    try {
      const dump = pgTool('pg_dump', url, ['--format=custom', '--no-owner', '--no-privileges', '--snapshot=' + id]);
      dump.stdin.end();
      async function* plain() {
        yield Buffer.from(JSON.stringify(result) + '\n');
        yield* dump.stdout;
        // A failed dump must not end as a complete file.
        await dump.done;
      }
      const source = Readable.toWeb(Readable.from(plain())) as ReadableStream<Uint8Array>;
      const encrypted = await encrypter.encrypt(source as never);
      await pipeline(Readable.fromWeb(encrypted as unknown as ReadableStream), output);
      await rename(partial, file);
    } catch (error) {
      output.destroy();
      await rm(partial, { force: true });
      throw error;
    }
    return result;
  }, snapshot);
  return { file, manifest, removed: await prune(directory, now) };
}

/** Backups from 30 or more calendar days ago (UTC). Other files stay. */
async function prune(directory: string, now: Date) {
  const removed: string[] = [];
  for (const name of await readdir(directory)) {
    const [, year, month, day] = /^dd-(\d{4})(\d{2})(\d{2})T\d{6}Z\.age(?:\.partial)?$/.exec(name) ?? [];
    if (!year) continue;
    const today = Date.UTC(now.getUTCFullYear(), now.getUTCMonth(), now.getUTCDate());
    if (today - Date.UTC(+year, +month - 1, +day) < retentionDays * 24 * hours) continue;
    await rm(join(directory, name));
    removed.push(name);
  }
  return removed.sort();
}

async function open(file: string, identity: string) {
  const decrypter = new Decrypter();
  decrypter.addIdentity(identity);
  const encrypted = Readable.toWeb(createReadStream(file)) as ReadableStream<Uint8Array>;
  const plain = await decrypter.decrypt(encrypted as never);
  const chunks = Readable.fromWeb(plain as unknown as ReadableStream)[Symbol.asyncIterator]();
  let head = Buffer.alloc(0);
  let end = -1;
  while (end < 0) {
    const { done, value } = await chunks.next();
    if (done || head.length > 1_000_000) throw new Error('No manifest');
    head = Buffer.concat([head, value]);
    end = head.indexOf('\n');
  }
  const manifest = manifestSchema.parse(JSON.parse(head.subarray(0, end).toString('utf8')));
  async function* dump() {
    yield head.subarray(end + 1);
    yield* { [Symbol.asyncIterator]: () => chunks };
  }
  return { manifest, dump };
}

/** Reads the whole file, because a cut or changed end shows only there. */
async function check(file: string, identity: string) {
  try {
    const { dump } = await open(file, identity);
    for await (const _ of dump());
  } catch {
    throw new Error('Yedek açılamadı. Dosya eksik ya da bozuk, veya anahtar bu yedeğin değil.');
  }
}

/**
 * Restores into an empty database and compares every table with the backup.
 * It never overwrites: a database that holds anything is refused.
 */
export async function restoreBackup(options: { file: string; identity: string; url: string }) {
  const { file, url } = options;
  const identity = options.identity.split('\n').find((line) => line.startsWith('AGE-SECRET-KEY-'))?.trim();
  if (!identity) throw new Error('Anahtar dosyasında açma anahtarı yok.');
  await check(file, identity);
  const adapter = new PrismaPg({ connectionString: url, connectionTimeoutMillis: 5000 });
  const target = new PrismaClient({ adapter });
  try {
    const [{ used }] = await target.$queryRaw<{ used: boolean }[]>`
      SELECT EXISTS (SELECT FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
        WHERE n.nspname <> 'information_schema' AND n.nspname NOT LIKE 'pg\\_%') AS used`;
    if (used) throw new Error('Hedef veritabanı boş değil. Hiçbir şey yazılmadı.');

    const { manifest, dump } = await open(file, identity);
    const restore = pgTool('pg_restore', url, [
      '--single-transaction',
      '--exit-on-error',
      '--no-owner',
      '--no-privileges',
      '--dbname=' + databaseName(url),
    ]);
    restore.stdout.resume();
    const [sent, finished] = await Promise.allSettled([pipeline(dump(), restore.stdin), restore.done]);
    // The reason of the tool says more than the closed pipe it leaves behind.
    if (finished.status === 'rejected') throw finished.reason;
    if (sent.status === 'rejected') throw sent.reason;

    const tables = await target.$transaction(contents, snapshot);
    const different = [...new Set([...Object.keys(manifest.tables), ...Object.keys(tables)])].filter(
      (name) =>
        tables[name]?.rows !== manifest.tables[name]?.rows || tables[name]?.hash !== manifest.tables[name]?.hash,
    );
    if (different.length)
      throw new Error('Geri yüklenen veri yedekle aynı değil: ' + different.join(', '));
    return manifest;
  } finally {
    await target.$disconnect();
  }
}
