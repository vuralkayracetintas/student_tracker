import { LedgerEntry, PaymentMethod } from '@prisma/client';
import { Area, Tx } from '../lessons/access';
import { localDay } from '../lessons/rules';

const graceDays = 7;
const defaultZone = 'Europe/Istanbul';

export type Line = {
  id: string;
  kind: 'lesson' | LedgerEntry['kind'];
  day: string;
  title: string;
  amount: number;
  credits: number;
  note: string;
  method: PaymentMethod | null;
  voided: boolean;
  reason: string;
  recordedAt: Date;
  voidedAt: Date | null;
};

const plus = (day: string, days: number) =>
  new Date(Date.parse(day) + days * 86400000).toISOString().slice(0, 10);

export async function currentDay(tx: Tx, workspaceId: string) {
  const hours = await tx.availability.findUnique({ where: { workspaceId }, select: { zone: true } });
  return localDay(new Date(), hours?.zone ?? defaultZone);
}

/** Every charge, package movement and payment by student, newest first. */
export async function readLines(tx: Tx, area: Area, studentId?: string) {
  const where = { workspaceId: area.workspaceId, ...(studentId && { studentId }) };
  const lessons = await tx.lesson.findMany({
    where: { ...where, status: 'completed' },
    select: {
      id: true,
      studentId: true,
      startsAt: true,
      zone: true,
      groupSubject: true,
      student: { select: { subject: true } },
      revisions: { orderBy: { version: 'desc' }, select: { amount: true, credits: true, topic: true, createdAt: true } },
    },
  });
  const entries = await tx.ledgerEntry.findMany({ where });
  const lines = new Map<string, Line[]>();
  const add = (student: string, line: Line) => {
    const list = lines.get(student);
    if (list) list.push(line);
    else lines.set(student, [line]);
  };
  for (const { revisions, ...row } of lessons) {
    // Only the latest result counts. Earlier ones were reversed.
    const [result] = revisions;
    if (!result || (!result.amount && !result.credits)) continue;
    // A correction that keeps the credit does not move the lesson in the package.
    const changed = revisions.findIndex((r) => r.credits !== result.credits);
    add(row.studentId, {
      id: row.id,
      kind: 'lesson',
      day: localDay(row.startsAt, row.zone),
      title: result.topic || (row.groupSubject ?? row.student.subject),
      amount: Number(result.amount),
      credits: -result.credits,
      note: '',
      method: null,
      voided: false,
      reason: '',
      recordedAt: revisions[changed < 0 ? revisions.length - 1 : changed - 1].createdAt,
      voidedAt: null,
    });
  }
  for (const row of entries) {
    add(row.studentId, {
      id: row.id,
      kind: row.kind,
      day: row.day.toISOString().slice(0, 10),
      title: row.title,
      amount: row.amount,
      credits: row.credits,
      note: row.note,
      method: row.method,
      voided: !!row.voidedAt,
      reason: row.voidReason ?? '',
      recordedAt: row.createdAt,
      voidedAt: row.voidedAt,
    });
  }
  for (const list of lines.values()) {
    list.sort((a, b) => b.day.localeCompare(a.day) || +b.recordedAt - +a.recordedAt);
  }
  return lines;
}

/**
 * Lessons left right after each package movement was recorded. The lesson day is
 * not used, because an older lesson can be taken from a package sold later.
 */
export function remaining(lines: Line[], credits: number) {
  const events = lines
    .filter((line) => line.credits)
    .flatMap((line) => [
      { id: line.id, at: +line.recordedAt, change: line.credits },
      ...(line.voidedAt ? [{ id: null, at: +line.voidedAt, change: -line.credits }] : []),
    ])
    .sort((a, b) => b.at - a.at);
  const left = new Map<string, number>();
  for (const event of events) {
    if (event.id) left.set(event.id, credits);
    credits -= event.change;
  }
  return left;
}

/** Payments settle the oldest debt first. A negative balance is money paid in advance. */
export function totals(lines: Line[], today: string) {
  let charged = 0;
  let paid = 0;
  let due = 0;
  for (const line of lines) {
    if (line.voided) continue;
    if (line.kind === 'payment') {
      paid += line.amount;
      continue;
    }
    charged += line.amount;
    if (plus(line.day, graceDays) <= today) due += line.amount;
  }
  // The first debt that the payments do not fully cover.
  let left = paid;
  let open: string | null = null;
  const debts = lines.filter((line) => !line.voided && line.kind !== 'payment' && line.amount);
  for (const line of debts.sort((a, b) => a.day.localeCompare(b.day))) {
    if (left < line.amount) {
      open = plus(line.day, graceDays);
      break;
    }
    left -= line.amount;
  }
  return { balance: charged - paid, overdue: Math.max(0, due - paid), due: open };
}

type Month = { month: string; charged: number; collected: number; weeks: number[] };

export function months(all: Iterable<Line[]>) {
  const result = new Map<string, Month>();
  for (const lines of all) {
    for (const line of lines) {
      if (line.voided || !line.amount) continue;
      const month = line.day.slice(0, 7);
      const row = result.get(month) ?? { month, charged: 0, collected: 0, weeks: [0, 0, 0, 0, 0] };
      if (line.kind === 'payment') {
        row.collected += line.amount;
        row.weeks[Math.floor((Number(line.day.slice(8)) - 1) / 7)] += line.amount;
      } else row.charged += line.amount;
      result.set(month, row);
    }
  }
  return [...result.values()].sort((a, b) => b.month.localeCompare(a.month));
}
