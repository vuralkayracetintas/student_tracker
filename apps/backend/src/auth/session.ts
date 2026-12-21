import { CanActivate, ExecutionContext, Injectable, UnauthorizedException } from '@nestjs/common';
import { createHash, randomBytes } from 'node:crypto';
import { Database } from './database';

export const digest = (secret: string) => createHash('sha256').update(secret).digest('hex');
export const secret = (bytes = 32) => randomBytes(bytes).toString('hex');
export const idleLimit = 30 * 24 * 60 * 60 * 1000;
export const unauthorized = () => new UnauthorizedException({ code: 'UNAUTHORIZED' });

export type Principal = { digest: string; userId: string };
export type AuthRequest = { headers: { authorization?: string }; principal: Principal };

@Injectable()
export class SessionGuard implements CanActivate {
  constructor(private readonly db: Database) {}

  async canActivate(context: ExecutionContext) {
    const request = context.switchToHttp().getRequest<AuthRequest>();
    const match = /^Bearer ([a-f0-9]{64})$/.exec(request.headers.authorization ?? '');
    if (!match) throw unauthorized();
    const key = digest(match[1]);
    const now = new Date();
    const rows = await this.db.session.updateManyAndReturn({
      where: {
        digest: key,
        revokedAt: null,
        user: { active: true },
        lastUsedAt: { gt: new Date(now.getTime() - idleLimit) },
      },
      data: { lastUsedAt: now },
      select: { userId: true, digest: true },
    });
    if (!rows.length) throw unauthorized();
    request.principal = rows[0];
    return true;
  }
}
