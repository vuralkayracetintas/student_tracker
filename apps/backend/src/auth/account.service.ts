import { ConflictException, ForbiddenException, Injectable } from '@nestjs/common';
import { Prisma, Role } from '@prisma/client';
import { Database } from './database';
import { Principal, unauthorized } from './session';

// Read and selection both apply the same user, active workspace and owner rules.
// A suspended teacher closes the area for the linked accounts too.
const activeMembership = (userId: string) => ({
  userId,
  active: true,
  workspace: { active: true, owner: { active: true } },
});
const allowedRole = (role: Role, userId: string, ownerId: string) =>
  role !== 'teacher' || userId === ownerId;

type Choice = { membershipId: string; role: Role };
const forbidden = () => new ForbiddenException({ code: 'CONTEXT_FORBIDDEN' });

@Injectable()
export class AccountService {
  constructor(private readonly db: Database) {}

  async me(principal: Principal) {
    const session = await this.db.session.findFirst({
      where: { ...principal, revokedAt: null, user: { active: true } },
      include: {
        user: {
          select: {
            id: true,
            email: true,
            memberships: {
              where: activeMembership(principal.userId),
              include: { roles: true, workspace: true },
              orderBy: { id: 'asc' },
            },
          },
        },
      },
    });
    if (!session) throw unauthorized();
    const { id, email } = session.user;
    const memberships = session.user.memberships
      .map((m) => ({
        id: m.id,
        workspace: { id: m.workspace.id, name: m.workspace.name },
        roles: m.roles
          .map((r) => r.role)
          .filter((role) => allowedRole(role, id, m.workspace.ownerId)),
      }))
      .filter((m) => m.roles.length > 0);
    const { role, membershipId } = session;
    const context =
      role &&
      membershipId &&
      memberships.some((m) => m.id === membershipId && m.roles.includes(role))
        ? { membershipId, role }
        : null;
    const selected = memberships.find(m => m.id === context?.membershipId);
    // A role alone never discloses a child. Read only the selected area's
    // current, accepted links and recheck the session in the same query.
    const linkedStudents = context && selected && context.role !== 'teacher'
      ? await this.db.student.findMany({
          where: {
            workspaceId: selected.workspace.id,
            invitations: { some: {
              acceptedById: id, role: context.role, acceptedAt: { not: null }, revokedAt: null,
            } },
            workspace: {
              active: true, owner: { active: true },
              memberships: { some: {
                id: context.membershipId, userId: id, active: true,
                roles: { some: {
                  role: context.role,
                  sessions: { some: { ...principal, revokedAt: null, user: { active: true } } },
                } },
              } },
            },
          },
          select: { fullName: true, subject: true },
          orderBy: [{ fullName: 'asc' }, { id: 'asc' }],
        })
      : [];
    return { user: { id, email }, memberships, context, linkedStudents };
  }

  async select(principal: Principal, choice: Choice) {
    const { userId } = principal;
    return this.db.$transaction(async (tx) => {
      const valid = await tx.membership.findFirst({
        where: {
          id: choice.membershipId,
          ...activeMembership(userId),
          roles: { some: { role: choice.role } },
        },
        select: { workspace: { select: { ownerId: true } } },
      });
      if (!valid || !allowedRole(choice.role, userId, valid.workspace.ownerId)) throw forbidden();
      const result = await tx.session.updateMany({
        where: { ...principal, revokedAt: null, user: { active: true } },
        data: choice,
      });
      if (!result.count) throw unauthorized();
      return choice;
    });
  }

  async create(principal: Principal, name: string) {
    const { userId } = principal;
    try {
      // Prisma's nested write commits ownership and role together.
      return await this.db.workspace.create({
        data: {
          ownerId: userId,
          name,
          memberships: { create: { userId, roles: { create: { role: 'teacher' } } } },
        },
        select: { id: true, name: true },
      });
    } catch (error) {
      if (error instanceof Prisma.PrismaClientKnownRequestError && error.code === 'P2002') {
        throw new ConflictException({ code: 'WORKSPACE_EXISTS' });
      }
      throw error;
    }
  }

  async logout(principal: Principal) {
    await this.db.session.updateMany({
      where: { ...principal, revokedAt: null },
      data: { revokedAt: new Date() },
    });
  }
}
