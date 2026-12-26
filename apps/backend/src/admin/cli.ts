import * as argon2 from 'argon2';
import { email } from '../auth/contracts';
import { Database } from '../auth/database';
import { secret } from '../auth/session';
import { adminKey, seal } from './secret-box';
import { totpSecret } from './totp';

const usage = 'Kullanım: npm run admin -- <create|reset|disable> <e-posta>';

/**
 * The only way to create an administrator. A new password and setup key are
 * shown once. A reset or disable also closes the open sessions.
 */
export async function manageAdmin(db: Database, command: string, address: string) {
  if (!['create', 'reset', 'disable'].includes(command)) throw new Error(usage);
  const target = email.parse(address);
  const fresh = command !== 'disable';
  const key = adminKey();
  if (fresh && !key) throw new Error('DD_ADMIN_KEY tanımlı değil.');
  const password = secret(12);
  const totp = totpSecret();
  const credentials = fresh && key && {
    passwordHash: await argon2.hash(password),
    totpSecret: seal(key, target, totp),
    totpStep: 0,
  };
  await db.$transaction(async (tx) => {
    const current = await tx.admin.findUnique({ where: { email: target } });
    if (command === 'create' ? current : !current)
      throw new Error(current ? 'Bu yönetici zaten var.' : 'Yönetici bulunamadı.');
    const admin = credentials
      ? await tx.admin.upsert({
          where: { email: target },
          create: { email: target, ...credentials },
          update: { ...credentials, active: true },
        })
      : await tx.admin.update({ where: { email: target }, data: { active: false } });
    await tx.adminSession.updateMany({
      where: { adminId: admin.id, revokedAt: null },
      data: { revokedAt: new Date() },
    });
    await tx.auditEvent.create({
      data: {
        adminId: admin.id,
        action: ({ create: 'admin_created', reset: 'admin_reset', disable: 'admin_disabled' } as const)[
          command as 'create'
        ],
      },
    });
  });
  if (!fresh) return null;
  const label = encodeURIComponent('Ders Defteri:' + target);
  const uri = `otpauth://totp/${label}?secret=${totp}&issuer=Ders%20Defteri`;
  return { password, totp, uri };
}

async function main() {
  const [command, address] = process.argv.slice(2);
  if (!command || !address) throw new Error(usage);
  if (!process.env.DATABASE_URL) throw new Error('DATABASE_URL tanımlı değil.');
  const db = new Database();
  try {
    const created = await manageAdmin(db, command, address);
    console.log(
      created
        ? [
            'Bu bilgiler bir daha gösterilmez.',
            'Şifre: ' + created.password,
            'Doğrulama uygulaması anahtarı: ' + created.totp,
            created.uri,
          ].join('\n')
        : 'Yönetici kapatıldı.',
    );
  } finally {
    await db.$disconnect();
  }
}

if (require.main === module)
  main().catch((error: unknown) => {
    // A database error may carry connection details.
    const known = error instanceof Error && error.constructor === Error;
    console.error(known ? error.message : 'İşlem yapılamadı. E-postayı ve veritabanını kontrol et.');
    process.exitCode = 1;
  });
