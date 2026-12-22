import { NotFoundException } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { Principal } from '../auth/session';
import { teacherWorkspace } from '../students/access';

export const missing = () => new NotFoundException({ code: 'INVITATION_NOT_FOUND' });

// Serialize invitation writes per workspace, including unlinking the last
// student of a role while another child is being linked in that same area.
// NO KEY UPDATE still lets unrelated inserts verify the workspace foreign key.
export async function lockArea(tx: Prisma.TransactionClient, id: string) {
  await tx.$queryRaw`SELECT id FROM "Workspace" WHERE id = ${id}::uuid FOR NO KEY UPDATE`;
}

export async function ownedStudent(tx: Prisma.TransactionClient, actor: Principal, id: string, lock = false) {
  const workspaceId = await teacherWorkspace(tx, actor);
  if (lock) {
    await lockArea(tx, workspaceId);
    // The selected context may have changed while another writer held the lock.
    if (await teacherWorkspace(tx, actor) !== workspaceId) throw missing();
  }
  const student = await tx.student.findFirst({
    where: { id, workspaceId, workspace: { active: true, ownerId: actor.userId } },
    select: { id: true },
  });
  if (!student) throw missing();
  return workspaceId;
}
