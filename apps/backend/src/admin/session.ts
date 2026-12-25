import { CanActivate, ExecutionContext, Injectable } from '@nestjs/common';
import { Database } from '../auth/database';
import { digest, unauthorized } from '../auth/session';

export const adminIdle = 30 * 60 * 1000;
export const adminLifetime = 12 * 60 * 60 * 1000;
export type AdminPrincipal = { digest: string; adminId: string };
export type AdminRequest = { headers: { authorization?: string }; admin: AdminPrincipal };

/** Reads only administrator sessions. The token of a user never matches one. */
@Injectable()
export class AdminGuard implements CanActivate {
  constructor(private readonly db: Database) {}

  async canActivate(context: ExecutionContext) {
    const request = context.switchToHttp().getRequest<AdminRequest>();
    const match = /^Bearer ([a-f0-9]{64})$/.exec(request.headers.authorization ?? '');
    if (!match) throw unauthorized();
    const now = Date.now();
    const rows = await this.db.adminSession.updateManyAndReturn({
      where: {
        digest: digest(match[1]),
        revokedAt: null,
        admin: { active: true },
        lastUsedAt: { gt: new Date(now - adminIdle) },
        createdAt: { gt: new Date(now - adminLifetime) },
      },
      data: { lastUsedAt: new Date(now) },
      select: { adminId: true, digest: true },
    });
    if (!rows.length) throw unauthorized();
    request.admin = rows[0];
    return true;
  }
}
