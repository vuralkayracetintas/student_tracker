import { Injectable } from '@nestjs/common';
import { Database } from '../auth/database';
import { Principal } from '../auth/session';
import { access } from '../lessons/access';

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
