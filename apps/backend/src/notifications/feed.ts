import { Prisma } from '@prisma/client';
import { areaZone, openDues, readLines } from '../finance/statement';
import { Area, Tx } from '../lessons/access';
import { dayStart, localDay } from '../lessons/rules';
import { links, unread } from '../messages/links';
import { Settings } from './contracts';

const minute = 60000;
const day = 1440 * minute;
const historyDays = 7;
const plannedDays = 30;
const maxItems = 100;
// iOS keeps at most 64 pending notifications for an app.
const maxReminders = 50;

export type Kind =
  | 'lesson'
  | 'due'
  | 'request'
  | 'offer'
  | 'accepted'
  | 'rejected'
  | 'assigned'
  | 'handedIn'
  | 'reviewed'
  | 'overdue'
  | 'message';
type Item = {
  key: string;
  kind: Kind;
  at: Date;
  person: string;
  title: string;
  /** The lesson, due or message time, when there is one. */
  when: Date | null;
  /** Full days since a debt became overdue, on the calendar of the workspace. */
  late?: number;
  /** A lesson or a conversation for their own news, otherwise the student. */
  target: string;
};

const roster = { select: { fullName: true, subject: true } } as const;

async function lessonAlerts(tx: Tx, area: Area, lead: number, now: Date, from: Date, to: Date): Promise<Item[]> {
  const rows = await tx.lesson.findMany({
    where: {
      student: area.student,
      ...(area.teacher && { primaryRow: true }),
      status: { in: ['planned', 'active'] },
      // A reminder has no use after its lesson.
      endsAt: { gt: now },
      startsAt: { gt: new Date(+from + lead * minute), lte: new Date(+to + lead * minute) },
    },
    select: { id: true, startsAt: true, groupName: true, groupSubject: true, student: roster },
    orderBy: [{ startsAt: 'asc' }, { id: 'asc' }],
    take: maxItems,
  });
  return rows.map((row) => ({
    key: 'lesson/' + row.id,
    kind: 'lesson',
    at: new Date(+row.startsAt - lead * minute),
    person: (area.teacher && row.groupName) || row.student.fullName,
    title: row.groupSubject ?? row.student.subject,
    when: row.startsAt,
    target: row.id,
  }));
}

async function dueAlerts(tx: Tx, area: Area, lead: number, now: Date, from: Date, to: Date): Promise<Item[]> {
  const open: Prisma.RecipientWhereInput = { student: area.student, status: { in: ['assigned', 'revise'] } };
  const rows = await tx.assignment.findMany({
    where: {
      workspaceId: area.workspaceId,
      dueAt: {
        gt: new Date(Math.max(+now, +from + lead * minute)),
        lte: new Date(+to + lead * minute),
      },
      recipients: { some: open },
    },
    select: {
      id: true,
      title: true,
      dueAt: true,
      groupName: true,
      recipients: {
        where: open,
        select: { studentId: true, student: roster },
        orderBy: { studentId: 'asc' },
      },
    },
    orderBy: [{ dueAt: 'asc' }, { id: 'asc' }],
    take: maxItems,
  });
  return rows.flatMap((row) =>
    // The teacher hears once about group homework, a guardian once per child.
    (area.teacher ? row.recipients.slice(0, 1) : row.recipients).map((r) => ({
      key: 'due/' + row.id + (area.teacher ? '' : '/' + r.studentId),
      kind: 'due' as const,
      at: new Date(+row.dueAt - lead * minute),
      person: (area.teacher && row.groupName) || r.student.fullName,
      title: row.title,
      when: row.dueAt,
      target: r.studentId,
    })),
  );
}

async function homeworkNews(tx: Tx, area: Area, after: Date): Promise<Item[]> {
  const entries = await tx.workEntry.findMany({
    where: {
      createdAt: { gt: after },
      recipient: { student: area.student },
      ...(area.teacher
        ? { status: 'submitted', fromStudent: true }
        : { status: { in: ['revise', 'completed'] } }),
    },
    select: {
      version: true,
      createdAt: true,
      recipient: {
        select: {
          id: true,
          version: true,
          studentId: true,
          student: roster,
          assignment: { select: { title: true } },
        },
      },
    },
    orderBy: { createdAt: 'desc' },
    take: maxItems,
  });
  const items: Item[] = entries
    // A review that was taken back is no longer news.
    .filter((entry) => area.teacher || entry.version === entry.recipient.version)
    .map(({ recipient: r, version, createdAt }) => ({
      key: 'work/' + r.id + '/' + version,
      kind: area.teacher ? 'handedIn' : 'reviewed',
      at: createdAt,
      person: r.student.fullName,
      title: r.assignment.title,
      when: null,
      target: r.studentId,
    }));
  if (area.teacher) return items;
  const assigned = await tx.recipient.findMany({
    where: { student: area.student, assignment: { createdAt: { gt: after } } },
    select: {
      id: true,
      studentId: true,
      student: roster,
      assignment: { select: { title: true, dueAt: true, createdAt: true } },
    },
    orderBy: { assignment: { createdAt: 'desc' } },
    take: maxItems,
  });
  return items.concat(
    assigned.map((r) => ({
      key: 'assigned/' + r.id,
      kind: 'assigned',
      at: r.assignment.createdAt,
      person: r.student.fullName,
      title: r.assignment.title,
      when: r.assignment.dueAt,
      target: r.studentId,
    })),
  );
}

async function requestNews(tx: Tx, area: Area, userId: string, after: Date): Promise<Item[]> {
  const rows = await tx.lessonRequest.findMany({
    where: {
      student: area.student,
      ...(!area.teacher && { authorId: userId }),
      OR: [{ createdAt: { gt: after }, status: 'pending' }, { answeredAt: { gt: after } }],
    },
    include: { student: roster },
    orderBy: { createdAt: 'desc' },
    take: maxItems,
  });
  return rows.flatMap((row) => {
    const { id, status, authorId, answeredAt, answeredById } = row;
    // Each side hears only what the other one did.
    const heard = answeredAt ? (answeredById === authorId) === area.teacher : area.teacher;
    if (!heard) return [];
    return {
      key: 'request/' + id + '/' + status,
      kind: status === 'pending' ? 'request' : status === 'proposed' ? 'offer' : status,
      at: answeredAt ?? row.createdAt,
      person: row.student.fullName,
      title: row.student.subject,
      when: row.startsAt,
      target: row.studentId,
    };
  });
}

async function overdueNews(tx: Tx, area: Area, now: Date, after: Date): Promise<Item[]> {
  const zone = await areaZone(tx, area.workspaceId);
  const today = localDay(now, zone);
  const lines = await readLines(tx, area);
  const students = await tx.student.findMany({ where: area.student, select: { id: true, fullName: true } });
  return students.flatMap(({ id, fullName }) => {
    // Debts of the same day are one piece of news.
    const dues = [...new Set(openDues(lines.get(id) ?? []))].filter((due) => due <= today);
    return dues.flatMap((due) => {
      const at = dayStart(due, zone);
      if (at <= after) return [];
      return {
        key: 'overdue/' + id + '/' + due,
        kind: 'overdue' as const,
        at,
        person: fullName,
        title: '',
        when: null,
        late: (Date.parse(today) - Date.parse(due)) / day,
        target: id,
      };
    });
  });
}

/** One item per conversation, without the text. It goes away once the messages are seen. */
async function messageNews(tx: Tx, area: Area, userId: string, after: Date): Promise<Item[]> {
  const waiting = await unread(tx, area, userId);
  const rows = await tx.invitation.findMany({
    where: { ...links(area, userId), id: { in: [...waiting.keys()] } },
    select: {
      id: true,
      role: true,
      email: true,
      student: { select: { fullName: true, workspace: { select: { name: true } } } },
    },
  });
  return rows.flatMap(({ id, role, email, student }) => {
    const at = waiting.get(id)!.latest;
    if (at <= after) return [];
    return {
      key: 'message/' + id,
      kind: 'message' as const,
      at,
      person: student.fullName,
      title: area.teacher ? (role === 'guardian' ? email : '') : student.workspace.name,
      when: at,
      target: id,
    };
  });
}

/**
 * News of the last week, read from the records with the current permissions.
 * Nothing is copied, so a removed link or a cancelled lesson leaves no trace.
 */
export async function news(tx: Tx, area: Area, userId: string, settings: Settings, now: Date) {
  const after = new Date(+now - historyDays * day);
  const { lessonLead, homeworkLead } = settings;
  const items = await messageNews(tx, area, userId, after);
  if (lessonLead !== null) items.push(...(await lessonAlerts(tx, area, lessonLead, now, after, now)));
  if (homeworkLead !== null) {
    items.push(...(await dueAlerts(tx, area, homeworkLead, now, after, now)));
    items.push(...(await homeworkNews(tx, area, after)));
  }
  if (settings.requests && area.role !== 'guardian') {
    items.push(...(await requestNews(tx, area, userId, after)));
  }
  if (settings.payments && area.teacher) items.push(...(await overdueNews(tx, area, now, after)));
  return items.sort((a, b) => +b.at - +a.at || a.key.localeCompare(b.key)).slice(0, maxItems);
}

/** What the device shows later on its own. It can appear on a lock screen, so it names nobody. */
export async function reminders(tx: Tx, area: Area, settings: Settings, now: Date) {
  const until = new Date(+now + plannedDays * day);
  const { lessonLead, homeworkLead } = settings;
  const items: Item[] = [];
  if (lessonLead !== null) items.push(...(await lessonAlerts(tx, area, lessonLead, now, now, until)));
  if (homeworkLead !== null) items.push(...(await dueAlerts(tx, area, homeworkLead, now, now, until)));
  return items
    .sort((a, b) => +a.at - +b.at || a.key.localeCompare(b.key))
    .slice(0, maxReminders)
    .map(({ key, kind, at, title, when }) => ({ key, kind, at, title, when }));
}
