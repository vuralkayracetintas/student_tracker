import { Injectable } from '@nestjs/common';
import { Prisma, Role } from '@prisma/client';
import { z } from 'zod';
import { Database } from '../auth/database';
import { Principal } from '../auth/session';
import { access, Area, missing, Tx } from '../lessons/access';
import { writeCommand } from '../lessons/command';
import * as c from './contracts';
import { links, unread } from './links';

const everyone: Role[] = ['teacher', 'student', 'guardian'];
const pageSize = 50;

const described = {
  id: true,
  role: true,
  email: true,
  student: { select: { fullName: true, subject: true, workspace: { select: { name: true } } } },
} as const;
type Described = Prisma.InvitationGetPayload<{ select: typeof described }>;

const describe = ({ id, role, email, student }: Described, { teacher }: Area) => ({
  id,
  role,
  fullName: student.fullName,
  subject: student.subject,
  workspace: student.workspace.name,
  ...(teacher && { email }),
});

const listed = { id: true, fromTeacher: true, text: true, createdAt: true, withdrawnAt: true } as const;
type Listed = Prisma.MessageGetPayload<{ select: typeof listed }>;

/** Image contents are read one at a time, so the lists only tell that one exists. */
async function present(tx: Tx, rows: Listed[], { teacher }: Area) {
  const pictured = await tx.message.findMany({
    where: { id: { in: rows.map((row) => row.id) }, image: { not: null } },
    select: { id: true },
  });
  const images = new Set(pictured.map((row) => row.id));
  return rows.map(({ fromTeacher, withdrawnAt, ...row }) => ({
    ...row,
    mine: fromTeacher === teacher,
    hasImage: images.has(row.id),
    withdrawn: !!withdrawnAt,
  }));
}

@Injectable()
export class MessagesService {
  constructor(private readonly db: Database) {}

  private reading<T>(actor: Principal, fn: (tx: Tx, area: Area) => Promise<T>) {
    return this.db.$transaction(async (tx) => fn(tx, await access(tx, actor, everyone)), {
      isolationLevel: Prisma.TransactionIsolationLevel.RepeatableRead,
    });
  }

  // Both writes can be repeated safely, so they need no operation key.
  private writing(actor: Principal, fn: (tx: Tx, area: Area) => Promise<unknown>) {
    return this.db.$transaction(async (tx) => {
      await fn(tx, await access(tx, actor, everyone, true));
      return {};
    });
  }

  threads(actor: Principal) {
    return this.reading(actor, async (tx, area) => {
      const rows = await tx.invitation.findMany({
        where: links(area, actor.userId),
        select: {
          ...described,
          messages: { orderBy: { seq: 'desc' }, take: 1, select: { ...listed, seq: true } },
        },
        orderBy: [{ student: { fullName: 'asc' } }, { id: 'asc' }],
      });
      const waiting = await unread(tx, area, actor.userId);
      const newest = rows.flatMap((row) => row.messages).map(({ seq: _, ...message }) => message);
      const last = new Map((await present(tx, newest, area)).map((message) => [message.id, message]));
      const order = (row: (typeof rows)[number]) => row.messages[0]?.seq ?? 0;
      return {
        threads: rows
          .sort((a, b) => order(b) - order(a))
          .map((row) => ({
            ...describe(row, area),
            last: last.get(row.messages[0]?.id) ?? null,
            unread: waiting.get(row.id)?.count ?? 0,
          })),
      };
    });
  }

  read(actor: Principal, id: string, before?: string) {
    return this.reading(actor, async (tx, area) => {
      const thread = await tx.invitation.findFirst({
        where: { ...links(area, actor.userId), id },
        select: described,
      });
      if (!thread) missing();
      const from = before ? await position(tx, id, before) : undefined;
      const rows = await tx.message.findMany({
        where: { invitationId: id, seq: { lt: from } },
        orderBy: { seq: 'desc' },
        take: pageSize + 1,
        select: listed,
      });
      return {
        thread: describe(thread, area),
        items: await present(tx, rows.slice(0, pageSize).reverse(), area),
        more: rows.length > pageSize,
      };
    });
  }

  image(actor: Principal, id: string, messageId: string) {
    return this.reading(actor, async (tx, area) => {
      const row = await tx.message.findFirst({
        where: { id: messageId, invitationId: id, invitation: links(area, actor.userId) },
        select: { image: true },
      });
      if (!row?.image) missing();
      return { image: row.image };
    });
  }

  send(actor: Principal, id: string, input: z.infer<typeof c.send>) {
    return writeCommand(
      this.db,
      actor,
      'message/' + id,
      input,
      async (tx, area) => {
        const { text, image } = input;
        return tx.message.create({
          data: { invitationId: id, fromTeacher: area.teacher, text, image },
          select: { id: true },
        });
      },
      everyone,
      // A receipt opens a closed conversation to neither side.
      (tx, area) => own(tx, area, actor, id),
    );
  }

  /** The mark only moves forward, so a late answer never makes a message new again. */
  seen(actor: Principal, id: string, until: string) {
    return this.writing(actor, async (tx, area) => {
      await own(tx, area, actor, id);
      const seq = await position(tx, id, until);
      const column = area.teacher ? 'teacherSeen' : 'memberSeen';
      await tx.invitation.updateMany({ where: { id, [column]: { lt: seq } }, data: { [column]: seq } });
    });
  }

  withdraw(actor: Principal, id: string, messageId: string) {
    return this.writing(actor, async (tx, area) => {
      await own(tx, area, actor, id);
      const where = { id: messageId, invitationId: id, fromTeacher: area.teacher };
      const row = await tx.message.findFirst({ where, select: { withdrawnAt: true } });
      if (!row) missing();
      if (row.withdrawnAt) return;
      await tx.message.update({
        where: { id: messageId },
        data: { text: '', image: null, withdrawnAt: new Date() },
      });
    });
  }
}

async function own(tx: Tx, area: Area, actor: Principal, id: string) {
  const row = await tx.invitation.findFirst({
    where: { ...links(area, actor.userId), id },
    select: { id: true },
  });
  if (!row) missing();
}

async function position(tx: Tx, invitationId: string, id: string) {
  const row = await tx.message.findFirst({ where: { id, invitationId }, select: { seq: true } });
  if (!row) missing();
  return row.seq;
}
