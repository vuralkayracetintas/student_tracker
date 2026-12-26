import { Injectable, Logger, ServiceUnavailableException } from '@nestjs/common';
import * as argon2 from 'argon2';
import { z } from 'zod';
import { Database } from '../auth/database';
import { PasswordWork } from '../auth/password-work';
import { digest, secret, unauthorized } from '../auth/session';
import { login } from './contracts';
import { adminKey, unseal } from './secret-box';
import { totpMatch } from './totp';

@Injectable()
export class AdminLoginService {
  constructor(private readonly db: Database) {}
  private readonly passwords = new PasswordWork();
  private readonly dummy = this.passwords.run(() => argon2.hash(secret()));

  /** Every refusal looks the same, whichever part was wrong. */
  async login({ email, password, code }: z.output<typeof login>) {
    const key = adminKey();
    if (!key) throw new ServiceUnavailableException({ code: 'ADMIN_UNAVAILABLE' });
    const admin = await this.db.admin.findUnique({ where: { email } });
    const hash = admin?.passwordHash ?? (await this.dummy);
    const known = await this.passwords.run(() => argon2.verify(hash, password));
    if (!admin) throw unauthorized();
    const setupKey = unseal(key, email, admin.totpSecret);
    // DD_ADMIN_KEY has changed or the record is older than it. A reset repairs both.
    if (!setupKey) Logger.warn({ event: 'admin_setup_key_unreadable', adminId: admin.id }, 'AdminLogin');
    const step = setupKey ? totpMatch(setupKey, code) : undefined;
    const token = secret();
    const opened =
      known &&
      step !== undefined &&
      (await this.db.$transaction(async (tx) => {
        // Uses the code up. A reset or another login may have come first.
        const claimed = await tx.admin.updateMany({
          where: {
            id: admin.id,
            active: true,
            passwordHash: admin.passwordHash,
            totpSecret: admin.totpSecret,
            totpStep: { lt: step },
          },
          data: { totpStep: step },
        });
        if (!claimed.count) return false;
        await tx.adminSession.create({ data: { adminId: admin.id, digest: digest(token) } });
        await tx.auditEvent.create({ data: { action: 'login', adminId: admin.id } });
        return true;
      }));
    if (!opened) {
      await this.db.auditEvent.create({ data: { action: 'login_failed', adminId: admin.id } });
      throw unauthorized();
    }
    return { token };
  }
}
