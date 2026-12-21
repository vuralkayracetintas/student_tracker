import { ConflictException, ForbiddenException, Injectable, NotFoundException } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { z } from 'zod';
import { Database } from '../auth/database';
import { Principal, secret } from '../auth/session';
import { pageSize, searchKey, studentInput, studentQuery } from './contracts';

const summary = { id: true, fullName: true, subject: true, grade: true } as const;
const profile = { ...summary, goal: true } as const;

@Injectable()
export class StudentsService {
  constructor(private readonly db: Database) {}

  private async workspace(tx: Prisma.TransactionClient, principal: Principal) {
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

  create(principal: Principal, input: z.infer<typeof studentInput>) {
    return this.db.$transaction(async (tx) => {
      const workspaceId = await this.workspace(tx, principal);
      const { fullName, subject, grade = null, goal = null, requestId = secret(16) } = input;
      // A retry can arrive while the first request is still committing.
      await tx.student.createMany({
        data: [{ workspaceId, requestId, fullName, subject, grade, goal, searchName: searchKey(fullName) }],
        skipDuplicates: true,
      });
      const row = await tx.student.findUniqueOrThrow({
        where: { workspaceId_requestId: { workspaceId, requestId } },
        select: profile,
      });
      if (row.fullName !== fullName || row.subject !== subject || row.grade !== grade || row.goal !== goal) {
        throw new ConflictException({ code: 'REQUEST_CONFLICT' });
      }
      return row;
    });
  }

  list(principal: Principal, input: z.infer<typeof studentQuery>) {
    const page = Number(input.page ?? 1);
    const q = searchKey(input.q ?? '').replace(/[\\%_]/g, '\\$&');
    return this.db.$transaction(async (tx) => {
      const workspaceId = await this.workspace(tx, principal);
      const where = { workspaceId, ...(q && { searchName: { contains: q } }) };
      const total = await tx.student.count({ where });
      const items = await tx.student.findMany({
        where, select: summary, orderBy: [{ createdAt: 'desc' }, { id: 'desc' }],
        skip: (page - 1) * pageSize, take: pageSize,
      });
      return { items, total, page, pageSize };
    }, { isolationLevel: Prisma.TransactionIsolationLevel.RepeatableRead });
  }

  get(principal: Principal, id: string) {
    return this.db.$transaction(async (tx) => {
      const workspaceId = await this.workspace(tx, principal);
      const row = await tx.student.findFirst({ where: { workspaceId, id }, select: profile });
      if (!row) throw new NotFoundException({ code: 'STUDENT_NOT_FOUND' });
      return row;
    });
  }
}
