import { Injectable } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { Database } from '../auth/database';
import { Principal } from '../auth/session';
import { access, Tx } from '../lessons/access';

/** Whether the account may use Plus features now. */
export async function hasPlus(tx: Tx, userId: string) {
  const current = { userId, endsAt: { gt: new Date() } };
  return !!(
    (await tx.subscription.findFirst({ where: current, select: { userId: true } })) ??
    (await tx.plusGift.findFirst({ where: current, select: { userId: true } }))
  );
}

export const membershipSelect = {
  subscription: { select: { plan: true, endsAt: true, renews: true } },
  gift: { select: { endsAt: true } },
} satisfies Prisma.UserSelect;

/** A purchase comes before a gift. Without a current one, the latest to end. */
export function membership(
  { subscription, gift }: Prisma.UserGetPayload<{ select: typeof membershipSelect }>,
  now = new Date(),
) {
  const rows = [
    ...(subscription ? [subscription] : []),
    ...(gift ? [{ plan: 'gift' as const, endsAt: gift.endsAt, renews: false }] : []),
  ].map((row) => ({ ...row, active: row.endsAt > now }));
  return (
    rows.find((row) => row.active) ??
    rows.sort((a, b) => b.endsAt.getTime() - a.endsAt.getTime())[0] ??
    null
  );
}

@Injectable()
export class SubscriptionService {
  constructor(private readonly db: Database) {}

  /** A cancelled membership stays active until the paid period ends. */
  read(actor: Principal) {
    return this.db.$transaction(async (tx) => {
      await access(tx, actor, ['teacher']);
      const user = await tx.user.findUniqueOrThrow({
        where: { id: actor.userId },
        select: membershipSelect,
      });
      return { membership: membership(user) };
    });
  }
}
