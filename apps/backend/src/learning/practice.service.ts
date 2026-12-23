import { Injectable } from '@nestjs/common';
import { z } from 'zod';
import { Database } from '../auth/database';
import { Principal } from '../auth/session';
import { access, Area, missing, Tx } from '../lessons/access';
import { writeCommand } from '../lessons/command';
import { conflict } from '../lessons/rules';
import * as c from './contracts';
import { focused, leeway, ownTarget, shortest } from './practice';

type Done = { id: string };

// Private to the student account. Teachers and guardians have no route to it.
@Injectable()
export class PracticeService {
  constructor(private readonly db: Database) {}

  private write<T extends { key: string }>(
    actor: Principal,
    event: string,
    input: T,
    fn: (tx: Tx, area: Area) => Promise<Done>,
  ) {
    return writeCommand(this.db, actor, event, input, fn, ['student']);
  }

  setFocus(actor: Principal, input: z.infer<typeof c.focusPlan>) {
    return this.write(actor, 'focusPlan', input, async (tx, area) => {
      const { key: _, studentId, ...plan } = input;
      await ownTarget(tx, area, studentId);
      const owner = { studentId, userId: actor.userId };
      await tx.focusPlan.upsert({
        where: { studentId_userId: owner },
        create: { ...owner, ...plan, workspaceId: area.workspaceId },
        update: plan,
      });
      return { id: studentId };
    });
  }

  // The area lock serializes starts, so a student never has two open sessions here.
  startFocus(actor: Principal, input: z.infer<typeof c.focusStart>) {
    return this.write(actor, 'focus', input, async (tx, area) => {
      const { key: _, ...data } = input;
      await ownTarget(tx, area, data.studentId, data.recipientId);
      const owner = { studentId: data.studentId, userId: actor.userId };
      if (await tx.focusSession.findFirst({ where: { ...owner, endedAt: null }, select: { id: true } }))
        conflict();
      const now = new Date();
      return tx.focusSession.create({
        data: {
          ...data,
          userId: actor.userId,
          workspaceId: area.workspaceId,
          startedAt: now,
          runningSince: now,
        },
        select: { id: true },
      });
    });
  }

  changeFocus(actor: Principal, id: string, input: z.infer<typeof c.focusChange>) {
    return this.write(actor, 'focus/' + id, input, async (tx, area) => {
      const row = await tx.focusSession.findFirst({
        where: { id, userId: actor.userId, student: area.student },
      });
      if (!row) missing();
      const { action } = input;
      if (row.endedAt) {
        // A second finish finds the session already recorded.
        if (action === 'finish') return { id };
        conflict();
      }
      if (action !== 'finish' && !!row.runningSince !== (action === 'pause')) conflict();
      const now = new Date();
      const limit = row.minutes * 60000;
      const spent = focused(row, now);
      const elapsedMs = action === 'finish' && spent + leeway >= limit ? limit : spent;
      if (action === 'finish' && elapsedMs < shortest) {
        await tx.focusSession.delete({ where: { id } });
        return { id: row.studentId };
      }
      await tx.focusSession.update({
        where: { id },
        data: {
          elapsedMs,
          runningSince: action === 'resume' ? now : null,
          ...(action === 'finish' && { endedAt: now }),
        },
      });
      return { id };
    });
  }

  addMistake(actor: Principal, input: z.infer<typeof c.mistake>) {
    return this.write(actor, 'mistake', input, async (tx, area) => {
      const { key: _, ...data } = input;
      await ownTarget(tx, area, data.studentId, data.recipientId);
      return tx.mistake.create({
        data: { ...data, userId: actor.userId, workspaceId: area.workspaceId },
        select: { id: true },
      });
    });
  }

  changeMistake(actor: Principal, id: string, input: z.infer<typeof c.mistakeChange>) {
    return this.write(actor, 'mistake/' + id, input, async (tx, area) => {
      const row = await tx.mistake.findFirst({
        where: { id, userId: actor.userId, student: area.student },
        select: { studentId: true },
      });
      if (!row) missing();
      if (input.action === 'remove') {
        await tx.mistake.delete({ where: { id } });
        return { id: row.studentId };
      }
      await tx.mistake.update({ where: { id }, data: { solved: input.solved } });
      return { id };
    });
  }

  mistakeImage(actor: Principal, id: string) {
    return this.db.$transaction(async (tx) => {
      const area = await access(tx, actor, ['student']);
      const row = await tx.mistake.findFirst({
        where: { id, userId: actor.userId, student: area.student },
        select: { image: true },
      });
      if (!row?.image) missing();
      return { image: row.image };
    });
  }

  addExam(actor: Principal, input: z.infer<typeof c.exam>) {
    return this.write(actor, 'exam', input, async (tx, area) => {
      const { key: _, day, ...data } = input;
      await ownTarget(tx, area, data.studentId);
      return tx.practiceExam.create({
        data: { ...data, day: new Date(day), userId: actor.userId, workspaceId: area.workspaceId },
        select: { id: true },
      });
    });
  }

  removeExam(actor: Principal, id: string, input: z.infer<typeof c.examRemoval>) {
    return this.write(actor, 'exam/' + id, input, async (tx, area) => {
      const row = await tx.practiceExam.findFirst({
        where: { id, userId: actor.userId, student: area.student },
        select: { studentId: true },
      });
      if (!row) missing();
      await tx.practiceExam.delete({ where: { id } });
      return { id: row.studentId };
    });
  }
}
