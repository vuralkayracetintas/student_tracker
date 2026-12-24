import { Injectable } from '@nestjs/common';
import { Database } from '../auth/database';
import { Principal } from '../auth/session';
import { access, Tx } from '../lessons/access';

/** Whether the account may use Plus features now. */
export async function hasPlus(tx: Tx, userId: string) {
  return !!(await tx.subscription.findFirst({
    where: { userId, endsAt: { gt: new Date() } },
    select: { userId: true },
  }));
}

@Injectable()
export class SubscriptionService {
  constructor(private readonly db: Database) {}

  /** A cancelled membership stays active until the paid period ends. */
  read(actor: Principal) {
    return this.db.$transaction(async (tx) => {
      await access(tx, actor, ['teacher']);
      const row = await tx.subscription.findUnique({
        where: { userId: actor.userId },
        select: { plan: true, endsAt: true, renews: true },
      });
      return { membership: row && { ...row, active: row.endsAt > new Date() } };
    });
  }
}
