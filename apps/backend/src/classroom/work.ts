import { Prisma, Recipient, WorkStatus } from '@prisma/client';
import { Tx } from '../lessons/access';
import { conflict } from '../lessons/rules';

// A returned hand-in is open again, so its earlier submission time no longer counts.
export function isLate(row: { status: WorkStatus; submittedAt: Date | null }, dueAt: Date, now: Date) {
  return (row.status === 'revise' ? now : (row.submittedAt ?? now)) > dueAt;
}

type Entry = Omit<Prisma.WorkEntryCreateWithoutRecipientInput, 'version' | 'status' | 'createdAt'>;

export async function advance(tx: Tx, row: Recipient, version: number, status: WorkStatus, entry: Entry) {
  const submitting = status === 'submitted';
  const from: WorkStatus[] = submitting ? ['assigned', 'revise'] : ['submitted', 'completed'];
  if (row.version !== version || !from.includes(row.status)) conflict();
  const now = new Date();
  return tx.recipient.update({
    where: { id: row.id },
    data: {
      status,
      version: { increment: 1 },
      ...(submitting && { submittedAt: now }),
      history: { create: { ...entry, status, version: version + 1, createdAt: now } },
    },
    select: { id: true },
  });
}

// History without image contents. Those are read one at a time.
export const history = {
  orderBy: { version: 'desc' },
  omit: { recipientId: true, image: true },
} as const;

export async function pictured(tx: Tx, recipient: Prisma.RecipientWhereInput) {
  const rows = await tx.workEntry.findMany({
    where: { recipient, image: { not: null } },
    select: { recipientId: true, version: true },
  });
  const keys = new Set(rows.map((row) => row.recipientId + '/' + row.version));
  return (recipientId: string, version: number) => keys.has(recipientId + '/' + version);
}
