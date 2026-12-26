import { readFile } from 'node:fs/promises';
import { Database } from '../auth/database';
import { createBackup, createIdentity, Manifest, restoreBackup } from './backup';

const usage = `Kullanım:
  npm run backup -- keygen <anahtar dosyası>
  npm run backup -- create <yedek klasörü>
  npm run backup -- restore <yedek dosyası>`;

function setting(name: string) {
  const value = process.env[name];
  if (!value) throw new Error(name + ' tanımlı değil.');
  return value;
}

const summary = ({ tables }: Manifest) => {
  const total = Object.values(tables).reduce((sum, table) => sum + table.rows, 0);
  const rows = (name: string) => tables[name]?.rows ?? 0;
  return `${Object.keys(tables).length} tablo, ${total} kayıt (${rows('Student')} öğrenci, ${rows('Lesson')} ders)`;
};

async function main() {
  const [command, path] = process.argv.slice(2);
  if (!path) throw new Error(usage);
  if (command === 'keygen') {
    const recipient = await createIdentity(path);
    console.log('Açma anahtarı yazıldı. Bu dosyayı sunucudan ayrı, güvenli iki yerde sakla.');
    console.log('Sunucuya yalnız bunu ver: DD_BACKUP_RECIPIENT=' + recipient);
  } else if (command === 'create') {
    const url = setting('DATABASE_URL');
    const recipient = setting('DD_BACKUP_RECIPIENT');
    const db = new Database();
    try {
      const { file, manifest, removed } = await createBackup(db, { url, directory: path, recipient });
      console.log('Yedek alındı: ' + file);
      console.log(summary(manifest));
      if (removed.length) console.log('Süresi dolan yedek silindi: ' + removed.join(', '));
    } finally {
      await db.$disconnect();
    }
  } else if (command === 'restore') {
    const url = setting('DD_RESTORE_DATABASE_URL');
    const identity = await readFile(setting('DD_BACKUP_IDENTITY_FILE'), 'utf8');
    const manifest = await restoreBackup({ file: path, identity, url });
    console.log(`${manifest.createdAt} tarihli yedek geri yüklendi. Bütün tablolar yedekle aynı.`);
    console.log(summary(manifest));
  } else throw new Error(usage);
}

if (require.main === module)
  main().catch((error: unknown) => {
    // A database error may carry connection details or records.
    const code = error instanceof Error && 'code' in error ? String(error.code) : '';
    const known = error instanceof Error && error.constructor === Error && !code;
    console.error(
      known
        ? error.message
        : `İşlem yapılamadı${code && ` (${code})`}. Yolları, izinleri ve veritabanı bağlantısını kontrol et.`,
    );
    process.exitCode = 1;
  });
