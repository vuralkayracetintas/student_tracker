import { ForbiddenException, NotFoundException } from '@nestjs/common';
import { Prisma, Role } from '@prisma/client';
import { Principal } from '../auth/session';
import { lockArea } from '../invitations/access';

export type Tx = Prisma.TransactionClient;
export function missing(): never {
  throw new NotFoundException({ code: 'LESSON_NOT_FOUND' });
}
export function forbidden(): never {
  throw new ForbiddenException({ code: 'CONTEXT_FORBIDDEN' });
}

async function selection(tx: Tx, actor: Principal) {
  const session = await tx.session.findFirst({
    where: {
      ...actor,
      revokedAt: null,
      user: { active: true },
      selection: {
        membership: {
          active: true,
          userId: actor.userId,
          workspace: { active: true, owner: { active: true } },
        },
      },
    },
    select: {
      selection: {
        select: {
          role: true,
          membership: { select: { workspaceId: true, workspace: { select: { ownerId: true } } } },
        },
      },
    },
  });
  const selected = session?.selection;
  if (!selected || (selected.role === 'teacher' && selected.membership.workspace.ownerId !== actor.userId))
    forbidden();
  return { role: selected.role, workspaceId: selected.membership.workspaceId };
}

export async function access(tx: Tx, actor: Principal, roles: Role[], write = false) {
  const { role, workspaceId } = await selection(tx, actor);
  if (!roles.includes(role)) forbidden();
  if (write) {
    await lockArea(tx, workspaceId);
    const current = await selection(tx, actor);
    if (current.workspaceId !== workspaceId || current.role !== role) forbidden();
  }
  const teacher = role === 'teacher';
  const student: Prisma.StudentWhereInput = {
    workspaceId,
    ...(!teacher && {
      invitations: {
        some: {
          acceptedById: actor.userId,
          acceptedAt: { not: null },
          revokedAt: null,
          role,
        },
      },
    }),
  };
  const visible: Prisma.LessonNoteWhereInput = teacher ? {} : { visibility: { in: [role, 'both'] } };
  return { role, workspaceId, teacher, student, visible };
}
export type Area = Awaited<ReturnType<typeof access>>;
