import { Tx, missing } from '../lessons/access';
import { conflict } from '../lessons/rules';

export const groupFields = {
  id: true,
  name: true,
  subject: true,
  version: true,
  members: { select: { studentId: true }, orderBy: { studentId: 'asc' } },
} as const;

export async function resolveTarget(
  tx: Tx,
  workspaceId: string,
  target: { studentId: string } | { groupId: string; groupVersion: number },
) {
  if ('studentId' in target) {
    const row = await tx.student.findFirst({
      where: { workspaceId, id: target.studentId },
      select: { id: true },
    });
    if (!row) missing();
    return { students: [row.id], groupName: null, groupSubject: null };
  }
  const group = await tx.studyGroup.findFirst({
    where: { workspaceId, id: target.groupId },
    select: groupFields,
  });
  if (!group) missing();
  if (group.version !== target.groupVersion || !group.members.length) conflict();
  return {
    students: group.members.map((m) => m.studentId),
    groupName: group.name,
    groupSubject: group.subject,
  };
}
