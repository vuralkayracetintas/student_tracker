import { Injectable } from '@nestjs/common';
import { Prisma, Role } from '@prisma/client';
import { z } from 'zod';
import { Database } from '../auth/database';
import { Principal } from '../auth/session';
import { access, Area, Tx } from '../lessons/access';
import * as c from './contracts';
import { news, reminders } from './feed';

const everyone: Role[] = ['teacher', 'student', 'guardian'];
const defaults: c.Settings = {
  lessonLead: 15,
  homeworkLead: 1440,
  payments: true,
  requests: true,
  quietStart: 1320,
  quietEnd: 480,
};

const mine = ({ workspaceId, role }: Area, userId: string) => ({
  workspaceId_userId_role: { workspaceId, userId, role },
});

@Injectable()
export class NotificationsService {
  constructor(private readonly db: Database) {}

  list(actor: Principal) {
    // Before the snapshot, so that news stored after it is not marked as read.
    const now = new Date();
    return this.db.$transaction(
      async (tx) => {
        const area = await access(tx, actor, everyone);
        const row = await tx.alertSetting.findUnique({
          where: mine(area, actor.userId),
          omit: { workspaceId: true, userId: true, role: true },
        });
        const { readAt = null, ...stored } = row ?? {};
        const settings = row ? (stored as c.Settings) : defaults;
        const items = await news(tx, area, actor.userId, settings, now);
        return {
          now,
          settings,
          items: items.map((item) => ({ ...item, unread: !readAt || item.at > readAt })),
          reminders: await reminders(tx, area, settings, now),
        };
      },
      { isolationLevel: Prisma.TransactionIsolationLevel.RepeatableRead },
    );
  }

  // Both writes can be repeated safely, so they need no operation key.
  private write(actor: Principal, fn: (tx: Tx, area: Area) => Promise<unknown>) {
    return this.db.$transaction(async (tx) => {
      await fn(tx, await access(tx, actor, everyone, true));
      return {};
    });
  }

  save(actor: Principal, input: c.Settings) {
    return this.write(actor, (tx, area) => {
      const where = mine(area, actor.userId);
      return tx.alertSetting.upsert({
        where,
        create: { ...where.workspaceId_userId_role, ...input },
        update: input,
      });
    });
  }

  read(actor: Principal, input: z.infer<typeof c.read>) {
    return this.write(actor, async (tx, area) => {
      const where = mine(area, actor.userId);
      const row = await tx.alertSetting.findUnique({ where, select: { readAt: true } });
      // A late or future answer never hides news that was not shown.
      const readAt = new Date(Math.min(Date.parse(input.until), Date.now()));
      if (row?.readAt && row.readAt >= readAt) return;
      await tx.alertSetting.upsert({
        where,
        create: { ...where.workspaceId_userId_role, ...defaults, readAt },
        update: { readAt },
      });
    });
  }
}
