import { BadRequestException, ConflictException, Injectable, NotFoundException } from '@nestjs/common';
import { AuditAction, Prisma } from '@prisma/client';
import { z } from 'zod';
import { Database } from '../auth/database';
import { membership, membershipSelect } from '../subscription/subscription.service';
import * as input from './contracts';
import { AdminPrincipal } from './session';

// The only account fields that leave this module. The name of the area, the
// students, the lessons and the finance records of a teacher are never read.
const accountSelect = {
  id: true,
  email: true,
  verifiedAt: true,
  active: true,
  ...membershipSelect,
} satisfies Prisma.UserSelect;
const view = ({ verifiedAt, subscription, gift, ...user }: Prisma.UserGetPayload<{ select: typeof accountSelect }>) => ({
  ...user,
  registeredAt: verifiedAt,
  membership: membership({ subscription, gift }),
  giftEndsAt: gift?.endsAt ?? null,
});

const eventSelect = {
  seq: true,
  action: true,
  reason: true,
  endsAt: true,
  createdAt: true,
  admin: { select: { email: true } },
  user: { select: { id: true, email: true } },
} satisfies Prisma.AuditEventSelect;
const event = ({ admin, ...row }: Prisma.AuditEventGetPayload<{ select: typeof eventSelect }>) => ({
  ...row,
  admin: admin.email,
});

const teacher = { workspace: { isNot: null } } satisfies Prisma.UserWhereInput;
const plus = (now: Date): Prisma.UserWhereInput => ({
  OR: [{ subscription: { endsAt: { gt: now } } }, { gift: { endsAt: { gt: now } } }],
});
const conflict = () => new ConflictException({ code: 'ACCOUNT_CONFLICT' });

@Injectable()
export class AdminService {
  constructor(private readonly db: Database) {}

  async me({ adminId }: AdminPrincipal) {
    const { email } = await this.db.admin.findUniqueOrThrow({ where: { id: adminId } });
    return { email };
  }

  async logout({ digest }: AdminPrincipal) {
    await this.db.adminSession.updateMany({
      where: { digest, revokedAt: null },
      data: { revokedAt: new Date() },
    });
  }

  async overview(scope: Prisma.UserWhereInput = {}) {
    const now = new Date();
    const paid = { endsAt: { gt: now } };
    const count = (where: Prisma.UserWhereInput) => this.db.user.count({ where: { AND: [scope, where] } });
    const linked = (role: 'student' | 'guardian') =>
      count({ acceptedInvitations: { some: { role, revokedAt: null } } });
    const [teachers, recent, suspended, monthly, yearly, gift, students, guardians] = await Promise.all([
      count(teacher),
      count({ ...teacher, verifiedAt: { gt: new Date(now.getTime() - 30 * 86_400_000) } }),
      count({ ...teacher, active: false }),
      count({ ...teacher, subscription: { ...paid, plan: 'monthly' } }),
      count({ ...teacher, subscription: { ...paid, plan: 'yearly' } }),
      count({ ...teacher, gift: paid, NOT: { subscription: paid } }),
      linked('student'),
      linked('guardian'),
    ]);
    return { teachers, recent, suspended, monthly, yearly, gift, students, guardians };
  }

  async accounts({ q, status, page }: z.output<typeof input.accountQuery>) {
    const where: Prisma.UserWhereInput = {
      ...teacher,
      // Prisma does not escape the wildcards of LIKE.
      ...(q && { email: { contains: q.replace(/[\\%_]/g, '\\$&') } }),
      ...(status === 'plus'
        ? plus(new Date())
        : status !== 'all' && { active: status === 'active' }),
    };
    const [total, rows] = await Promise.all([
      this.db.user.count({ where }),
      this.db.user.findMany({
        where,
        select: accountSelect,
        orderBy: [{ verifiedAt: 'desc' }, { id: 'asc' }],
        skip: (page - 1) * input.pageSize,
        take: input.pageSize,
      }),
    ]);
    return { items: rows.map(view), total, page, pageSize: input.pageSize };
  }

  /** Accounts that are not teachers are reported as missing. */
  async account(id: string) {
    const [user, events] = await Promise.all([
      this.db.user.findFirst({ where: { id, ...teacher }, select: accountSelect }),
      this.db.auditEvent.findMany({
        where: { userId: id },
        select: eventSelect,
        orderBy: { seq: 'desc' },
        take: 50,
      }),
    ]);
    if (!user) throw new NotFoundException({ code: 'ACCOUNT_NOT_FOUND' });
    return { account: view(user), events: events.map(event) };
  }

  async audit({ page }: z.output<typeof input.auditQuery>) {
    const [total, rows] = await Promise.all([
      this.db.auditEvent.count(),
      this.db.auditEvent.findMany({
        select: eventSelect,
        orderBy: { seq: 'desc' },
        skip: (page - 1) * input.pageSize,
        take: input.pageSize,
      }),
    ]);
    return { items: rows.map(event), total, page, pageSize: input.pageSize };
  }

  /** Every change and its record are stored together or not at all. */
  private async change(
    actor: AdminPrincipal,
    id: string,
    action: AuditAction,
    reason: string,
    work: (tx: Prisma.TransactionClient) => Promise<Date | void>,
  ) {
    await this.db.$transaction(async (tx) => {
      // The login of the account takes the same lock.
      await tx.$queryRaw`SELECT id FROM "User" WHERE id = ${id}::uuid FOR UPDATE`;
      if (!(await tx.user.count({ where: { id, ...teacher } })))
        throw new NotFoundException({ code: 'ACCOUNT_NOT_FOUND' });
      const endsAt = (await work(tx)) ?? null;
      await tx.auditEvent.create({
        data: { action, adminId: actor.adminId, userId: id, reason, endsAt },
      });
    });
    return this.account(id);
  }

  suspend(actor: AdminPrincipal, id: string, reason: string) {
    return this.change(actor, id, 'suspend', reason, async (tx) => {
      const { count } = await tx.user.updateMany({ where: { id, active: true }, data: { active: false } });
      if (!count) throw conflict();
      await tx.session.updateMany({ where: { userId: id, revokedAt: null }, data: { revokedAt: new Date() } });
    });
  }

  restore(actor: AdminPrincipal, id: string, reason: string) {
    return this.change(actor, id, 'restore', reason, async (tx) => {
      const { count } = await tx.user.updateMany({ where: { id, active: false }, data: { active: true } });
      if (!count) throw conflict();
    });
  }

  /** Replaces an earlier gift. The purchased membership is never touched. */
  async gift(actor: AdminPrincipal, id: string, { until, reason }: z.output<typeof input.giftInput>) {
    const now = new Date();
    const endsAt = input.endOfDay(until);
    if (endsAt <= now || endsAt.getTime() > now.getTime() + input.giftLimit * 86_400_000)
      throw new BadRequestException({ code: 'INVALID_INPUT' });
    return this.change(actor, id, 'gift', reason, async (tx) => {
      await tx.plusGift.upsert({
        where: { userId: id },
        create: { userId: id, startsAt: now, endsAt },
        update: { startsAt: now, endsAt },
      });
      return endsAt;
    });
  }

  revokeGift(actor: AdminPrincipal, id: string, reason: string) {
    return this.change(actor, id, 'gift_revoked', reason, async (tx) => {
      const where = { userId: id, endsAt: { gt: new Date() } };
      const current = await tx.plusGift.findFirst({ where });
      if (!current) throw conflict();
      await tx.plusGift.delete({ where: { userId: id } });
      return current.endsAt;
    });
  }
}
