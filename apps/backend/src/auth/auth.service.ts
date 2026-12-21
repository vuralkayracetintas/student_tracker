import { BadRequestException, Injectable, Logger, OnModuleDestroy, ServiceUnavailableException } from '@nestjs/common';
import { ThrottlerException } from '@nestjs/throttler';
import { setImmediate } from 'node:timers/promises';
import { Prisma, Purpose } from '@prisma/client';
import * as argon2 from 'argon2';
import { Database } from './database';
import { PasswordWork } from './password-work';
import { Mailbox } from './mailbox';
import { digest, secret, unauthorized } from './session';

const invalid = () => new BadRequestException({ code: 'INVALID_CODE' });
const lifetime = 15 * 60 * 1000;

@Injectable()
export class AuthService implements OnModuleDestroy {
  private readonly deliveries = new Set<Promise<void>>();
  private readonly passwords = new PasswordWork();
  private readonly dummy = this.passwords.run(() => argon2.hash(secret()));
  private readonly stopDelivery = new AbortController();
  private closing = false;

  async onModuleDestroy() {
    this.closing = true;
    if (!this.deliveries.size) return;
    let timer: NodeJS.Timeout | undefined;
    const deadline = new Promise<void>((resolve) => {
      timer = setTimeout(() => {
        this.stopDelivery.abort();
        Logger.warn({ event: 'delivery_shutdown_timeout', pending: this.deliveries.size }, 'AuthService');
        resolve();
      }, 3000);
    });
    try {
      await Promise.race([Promise.all(this.deliveries), deadline]);
    } finally {
      clearTimeout(timer);
    }
  }

  constructor(
    private readonly db: Database,
    private readonly mail: Mailbox,
  ) {}

  async request(email: string, purpose: Purpose, password?: string) {
    await this.mail.checkAvailability();
    const passwordHash = password === undefined ? null : await this.passwords.run(() => argon2.hash(password));
    // Both eligibility and delivery happen outside the 202 response path.
    if (this.closing) throw new ServiceUnavailableException({ code: 'MAIL_UNAVAILABLE' });
    if (this.deliveries.size >= 64) throw new ThrottlerException();
    const job = setImmediate()
      .then(() => this.issue(email, purpose, passwordHash))
      .catch(() => Logger.error({ event: 'challenge_delivery_failed', purpose }, 'AuthService'))
      .finally(() => this.deliveries.delete(job));
    this.deliveries.add(job);
  }

  private async issue(email: string, purpose: Purpose, passwordHash: string | null) {
    const { signal } = this.stopDelivery;
    signal.throwIfAborted();
    const user = await this.db.user.findUnique({ where: { email } });
    signal.throwIfAborted();
    await this.db.challenge.deleteMany({ where: { expiresAt: { lte: new Date() } } });
    if (purpose === 'verify' ? !!user : !user?.active) return;

    signal.throwIfAborted();
    const code = secret(16);
    const key = digest(code);
    await this.db.challenge.create({
      data: {
        digest: key,
        email,
        purpose,
        passwordHash,
        expiresAt: new Date(Date.now() + lifetime),
      },
    });
    try {
      signal.throwIfAborted();
      await this.mail.deliver(email, purpose, code, signal);
    } catch (error) {
      // After the deadline the database may already be disconnecting.
      if (!signal.aborted) await this.db.challenge.deleteMany({ where: { digest: key } });
      throw error;
    }
  }

  async complete(code: string, purpose: Purpose, password: string) {
    const key = digest(code);
    const candidate = await this.db.challenge.findUnique({ where: { digest: key } });
    if (!candidate || candidate.purpose !== purpose || candidate.expiresAt <= new Date())
      throw invalid();
    if (purpose === 'verify') {
      const hash = candidate.passwordHash;
      if (!hash || !(await this.passwords.run(() => argon2.verify(hash, password)))) throw invalid();
    }
    const replacement = purpose === 'reset' ? await this.passwords.run(() => argon2.hash(password)) : null;
    await this.db
      .$transaction(async (tx) => {
        const { email } = candidate;
        // Serialize the consumption of sibling codes for the same address.
        await tx.$queryRaw`SELECT 1 FROM "Challenge" WHERE "email" = ${email} ORDER BY digest FOR UPDATE`;
        const claimed = await tx.challenge.deleteMany({
          where: { digest: key, purpose, expiresAt: { gt: new Date() } },
        });
        if (!claimed.count) throw invalid();
        if (purpose === 'verify' && candidate.passwordHash) {
          await tx.user.create({ data: { email, passwordHash: candidate.passwordHash } });
        } else if (purpose === 'reset' && replacement) {
          const user = await tx.user.update({
            where: { email, active: true },
            data: { passwordHash: replacement },
          });
          await tx.session.updateMany({
            where: { userId: user.id, revokedAt: null },
            data: { revokedAt: new Date() },
          });
        } else {
          throw invalid();
        }
        await tx.challenge.deleteMany({ where: { email, purpose } });
      })
      .catch((error) => {
        if (
          error instanceof Prisma.PrismaClientKnownRequestError &&
          ['P2002', 'P2025'].includes(error.code)
        )
          throw invalid();
        throw error;
      });
  }

  async login(email: string, password: string) {
    const user = await this.db.user.findUnique({ where: { email } });
    const hash = user?.passwordHash ?? (await this.dummy);
    const matches = await this.passwords.run(() => argon2.verify(hash, password));
    if (!matches || !user?.active) throw unauthorized();
    const token = secret();
    await this.db.$transaction(async (tx) => {
      // A concurrent password reset must also invalidate this login.
      const [current] = await tx.$queryRaw<{ passwordHash: string }[]>`
        SELECT "passwordHash" FROM "User" WHERE id = ${user.id}::uuid AND active FOR UPDATE`;
      if (current?.passwordHash !== user.passwordHash) throw unauthorized();
      await tx.session.create({ data: { userId: user.id, digest: digest(token) } });
    });
    return { token };
  }
}
