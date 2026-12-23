import { ConflictException, Injectable } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { z } from 'zod';
import { Database } from '../auth/database';
import { digest, Principal, unauthorized } from '../auth/session';
import { lockArea, missing, ownedStudent } from './access';
import { inviteRole, newCode } from './code';
import { issue } from './contracts';
import { dropUnusedRole, grant } from './links';

const invitationLifetimeMs = 24 * 60 * 60 * 1000;
const columns = { id: true, role: true, email: true, expiresAt: true, acceptedAt: true } as const;
type Summary = Prisma.InvitationGetPayload<{ select: typeof columns }>;
function summary({ acceptedAt, ...row }: Summary) {
  return { ...row, linked: acceptedAt !== null };
}
const conflict = () => new ConflictException({ code: 'LINK_CONFLICT' });

async function address(tx: Prisma.TransactionClient, actor: Principal) {
  const session = await tx.session.findFirst({
    where: { ...actor, revokedAt: null, user: { active: true } },
    select: { user: { select: { email: true } } },
  });
  if (!session) throw unauthorized();
  return session.user.email;
}

@Injectable()
export class InvitationsService {
  constructor(private readonly db: Database) {}

  list(actor: Principal, studentId: string) {
    return this.db.$transaction(async tx => {
      await ownedStudent(tx, actor, studentId);
      const rows = await tx.invitation.findMany({
        where: {
          studentId, revokedAt: null,
          OR: [{ acceptedAt: { not: null } }, { expiresAt: { gt: new Date() } }],
        },
        select: columns, orderBy: { createdAt: 'desc' },
      });
      return { items: rows.map(summary) };
    }, { isolationLevel: Prisma.TransactionIsolationLevel.RepeatableRead });
  }

  create(actor: Principal, studentId: string, { role, email }: z.infer<typeof issue>) {
    return this.db.$transaction(async tx => {
      await ownedStudent(tx, actor, studentId, true);
      if (await address(tx, actor) === email) throw conflict();
      const active = { studentId, revokedAt: null };
      const targets: Prisma.InvitationWhereInput[] = [{ email }];
      if (role === 'student') targets.push({ role });
      if (await tx.invitation.findFirst({
        where: { ...active, acceptedAt: { not: null }, OR: targets }, select: { id: true },
      })) throw conflict();
      // Never silently replace a different recipient or a different role.
      const pending = { ...active, acceptedAt: null, expiresAt: { gt: new Date() } };
      if (await tx.invitation.findFirst({
        where: { ...pending, OR: targets, NOT: { email, role } }, select: { id: true },
      })) throw conflict();

      const code = newCode();
      const now = new Date();
      await tx.invitation.updateMany({
        where: { ...pending, role, email }, data: { revokedAt: now },
      });
      const row = await tx.invitation.create({
        data: {
          studentId, role, email, codeDigest: digest(code), createdAt: now,
          expiresAt: new Date(now.getTime() + invitationLifetimeMs),
        },
        select: columns,
      });
      return { invitation: summary(row), code };
    });
  }

  revoke(actor: Principal, studentId: string, id: string, linked: boolean) {
    return this.db.$transaction(async tx => {
      const workspaceId = await ownedStudent(tx, actor, studentId, true);
      const row = await tx.invitation.findFirst({
        // A stale cancellation must never remove a newly accepted link.
        where: { id, studentId, revokedAt: null, acceptedAt: linked ? { not: null } : null }, select: { role: true, acceptedById: true },
      });
      if (!row) throw missing();
      await tx.invitation.update({ where: { id }, data: { revokedAt: new Date() } });
      if (row.acceptedById && row.role === 'student') {
        // A replacement account must not inherit this student's pending offers.
        await tx.lessonRequest.updateMany({
          where: { studentId, authorId: row.acceptedById, status: { in: ['pending', 'proposed'] } },
          data: { status: 'rejected' },
        });
      }
      if (row.acceptedById) {
        await dropUnusedRole(tx, workspaceId, row.acceptedById, inviteRole.parse(row.role));
      }
    });
  }

  private async resolve(tx: Prisma.TransactionClient, actor: Principal, code: string, lock: boolean) {
    const codeDigest = digest(code);
    const email = await address(tx, actor);
    if (lock) {
      const target = await tx.invitation.findFirst({
        where: { codeDigest, email }, select: { student: { select: { workspaceId: true } } },
      });
      if (!target) throw missing();
      await lockArea(tx, target.student.workspaceId);
    }
    const row = await tx.invitation.findFirst({
      where: {
        codeDigest, email, acceptedAt: null, revokedAt: null, expiresAt: { gt: new Date() },
        student: { workspace: {
          active: true, ownerId: { not: actor.userId }, owner: { active: true },
          memberships: { none: { userId: actor.userId, active: false } },
        } },
      },
      select: { id: true, role: true, student: { select: {
        workspace: { select: { id: true, name: true } },
      } } },
    });
    if (!row || row.role === 'teacher') throw missing();
    return { id: row.id, role: row.role, workspace: row.student.workspace };
  }

  preview(actor: Principal, code: string) {
    return this.db.$transaction(async tx => {
      const { role, workspace } = await this.resolve(tx, actor, code, false);
      return { role, workspace: workspace.name };
    });
  }

  accept(actor: Principal, code: string) {
    return this.db.$transaction(async tx => {
      const { id, role, workspace } = await this.resolve(tx, actor, code, true);
      const email = await address(tx, actor);
      const now = new Date();
      const accepted = await tx.invitation.updateMany({
        where: { id, acceptedAt: null, revokedAt: null, expiresAt: { gt: now },
          email },
        data: { acceptedAt: now, acceptedById: actor.userId },
      });
      if (accepted.count !== 1) throw missing();
      await grant(tx, workspace.id, actor.userId, role);
    });
  }
}
