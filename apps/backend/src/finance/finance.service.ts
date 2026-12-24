import { BadRequestException, Injectable } from '@nestjs/common';
import { Prisma, Role } from '@prisma/client';
import { z } from 'zod';
import { Database } from '../auth/database';
import { Principal } from '../auth/session';
import { access, Area, missing, Tx } from '../lessons/access';
import { writeCommand } from '../lessons/command';
import { conflict } from '../lessons/rules';
import * as c from './contracts';
import { currentDay, months, readLines, remaining, totals } from './statement';

const identity = { id: true, fullName: true, subject: true, packageCredits: true } as const;

// Students have no route here. Expenses never reach the server.
@Injectable()
export class FinanceService {
  constructor(private readonly db: Database) {}

  private read<T>(actor: Principal, roles: Role[], fn: (tx: Tx, area: Area) => Promise<T>) {
    return this.db.$transaction(async (tx) => fn(tx, await access(tx, actor, roles)), {
      isolationLevel: Prisma.TransactionIsolationLevel.RepeatableRead,
    });
  }

  overview(actor: Principal) {
    return this.read(actor, ['teacher'], async (tx, area) => {
      const today = await currentDay(tx, area.workspaceId);
      const lines = await readLines(tx, area);
      const students = await tx.student.findMany({
        where: area.student,
        select: identity,
        orderBy: [{ fullName: 'asc' }, { id: 'asc' }],
      });
      return {
        today,
        students: students.map(({ packageCredits, ...row }) => ({
          ...row,
          credits: packageCredits,
          ...totals(lines.get(row.id) ?? [], today),
        })),
        months: months(lines.values()),
      };
    });
  }

  statement(actor: Principal, id: string) {
    return this.read(actor, ['teacher', 'guardian'], async (tx, area) => {
      const row = await tx.student.findFirst({
        where: { ...area.student, id },
        select: { ...identity, pricing: true, rate: true },
      });
      if (!row) missing();
      const { packageCredits, pricing, rate, ...student } = row;
      const today = await currentDay(tx, area.workspaceId);
      const all = (await readLines(tx, area, id)).get(id) ?? [];
      const left = remaining(all, packageCredits);
      const lines = all.map(({ recordedAt: _, voidedAt: __, ...line }) => ({
        ...line,
        left: left.get(line.id) ?? null,
      }));
      return {
        today,
        student,
        credits: packageCredits,
        ...totals(all, today),
        ...(area.teacher && { price: { pricing, rate } }),
        // A guardian sees neither the teacher's notes nor voided mistakes.
        lines: area.teacher
          ? lines
          : lines
              .filter((line) => !line.voided)
              .map(({ note: _, voided: __, reason: ___, method: ____, ...line }) => line),
      };
    });
  }

  add(actor: Principal, input: z.infer<typeof c.entry>) {
    return writeCommand(this.db, actor, 'ledger', input, async (tx, area) => {
      const { studentId, kind, amount, note } = input;
      const student = { ...area.student, id: studentId };
      if (!(await tx.student.findFirst({ where: student, select: { id: true } }))) missing();
      if (input.day > (await currentDay(tx, area.workspaceId))) {
        throw new BadRequestException({ code: 'INVALID_INPUT' });
      }
      const credits = input.kind === 'package' ? input.credits : 0;
      if (credits) {
        await tx.student.update({
          where: { id: studentId },
          data: { packageCredits: { increment: credits } },
        });
      }
      return tx.ledgerEntry.create({
        data: {
          workspaceId: area.workspaceId,
          studentId,
          kind,
          amount,
          note,
          credits,
          method: input.kind === 'payment' ? input.method : null,
          title: input.kind === 'period' ? input.title : '',
          day: new Date(input.day),
        },
        select: { id: true },
      });
    });
  }

  cancel(actor: Principal, id: string, input: z.infer<typeof c.cancellation>) {
    return writeCommand(this.db, actor, 'ledger/' + id, input, async (tx, area) => {
      const row = await tx.ledgerEntry.findFirst({ where: { id, workspaceId: area.workspaceId } });
      if (!row) missing();
      if (row.voidedAt) conflict();
      if (row.credits) {
        // Lessons already used from this package cannot be taken back.
        const { count } = await tx.student.updateMany({
          where: { id: row.studentId, packageCredits: { gte: row.credits } },
          data: { packageCredits: { decrement: row.credits } },
        });
        if (!count) conflict('PACKAGE_EMPTY');
      }
      return tx.ledgerEntry.update({
        where: { id },
        data: { voidedAt: new Date(), voidReason: input.reason },
        select: { id: true },
      });
    });
  }

  setPrice(actor: Principal, id: string, input: z.infer<typeof c.studentPrice>) {
    return writeCommand(this.db, actor, 'price/' + id, input, async (tx, area) => {
      const { pricing, rate } = input;
      const { count } = await tx.student.updateMany({
        where: { workspaceId: area.workspaceId, id },
        data: { pricing, rate },
      });
      if (!count) missing();
      return { id };
    });
  }
}
