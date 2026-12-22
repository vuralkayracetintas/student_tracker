import { ForbiddenException } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { Principal } from '../auth/session';

export async function teacherWorkspace(tx: Prisma.TransactionClient, principal: Principal) {
  const session = await tx.session.findFirst({
    where: {
      ...principal,
      revokedAt: null,
      user: { active: true },
      selection: {
        role: 'teacher',
        membership: {
          userId: principal.userId,
          active: true,
          workspace: { active: true, ownerId: principal.userId },
        },
      },
    },
    select: { selection: { select: { membership: { select: { workspaceId: true } } } } },
  });
  if (!session?.selection) throw new ForbiddenException({ code: 'CONTEXT_FORBIDDEN' });
  return session.selection.membership.workspaceId;
}
