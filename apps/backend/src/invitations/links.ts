import { Prisma } from '@prisma/client';
import { z } from 'zod';
import { inviteRole } from './code';
import { missing } from './access';

type TargetRole = z.infer<typeof inviteRole>;

export async function grant(tx: Prisma.TransactionClient, workspaceId: string, userId: string, role: TargetRole) {
  const membership = await tx.membership.upsert({
    where: { workspaceId_userId: { workspaceId, userId } },
    create: { workspaceId, userId },
    update: {},
  });
  if (!membership.active) throw missing();
  await tx.membershipRole.upsert({
    where: { membershipId_role: { membershipId: membership.id, role } },
    create: { membershipId: membership.id, role },
    update: {},
  });
}

export async function dropUnusedRole(tx: Prisma.TransactionClient, workspaceId: string, userId: string, role: TargetRole) {
  const remaining = await tx.invitation.findFirst({
    where: { student: { workspaceId }, acceptedById: userId, role, revokedAt: null },
    select: { id: true },
  });
  if (!remaining) {
    // ON DELETE SET NULL clears this selection on every device.
    await tx.membershipRole.deleteMany({ where: { membership: { workspaceId, userId }, role } });
  }
}
