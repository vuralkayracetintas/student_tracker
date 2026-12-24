import { Prisma } from '@prisma/client';
import { Area, Tx } from '../lessons/access';

type Reader = Pick<Area, 'workspaceId' | 'role' | 'teacher'>;

/** The conversations of the caller: only links that exist now, on either side. */
export function links({ workspaceId, role, teacher }: Reader, userId: string) {
  return {
    student: { workspaceId },
    acceptedAt: { not: null },
    revokedAt: null,
    ...(teacher ? { acceptedById: { not: null } } : { acceptedById: userId, role }),
  } satisfies Prisma.InvitationWhereInput;
}

/** Messages of the other side that the caller has not seen, by conversation. */
export async function unread(tx: Tx, area: Reader, userId: string) {
  const mine = await tx.invitation.findMany({ where: links(area, userId), select: { id: true } });
  const ids = mine.map((row) => row.id);
  const rows = await tx.$queryRaw<{ id: string; count: number; latest: Date }[]>`
    SELECT i.id, count(*)::int AS count, max(m."createdAt") AS latest
    FROM "Message" m JOIN "Invitation" i ON i.id = m."invitationId"
    WHERE i.id = ANY(${ids}::uuid[])
      AND m."fromTeacher" <> ${area.teacher}
      AND m."withdrawnAt" IS NULL
      AND m.seq > CASE WHEN ${area.teacher} THEN i."teacherSeen" ELSE i."memberSeen" END
    GROUP BY i.id`;
  return new Map(rows.map((row) => [row.id, row]));
}
