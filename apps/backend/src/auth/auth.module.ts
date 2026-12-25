import { Module } from '@nestjs/common';
import { ThrottlerModule } from '@nestjs/throttler';
import { AuthController, AccountController } from './auth.controller';
import { AdminLoginController } from '../admin/login.controller';
import { AccountService } from './account.service';
import { AuthService } from './auth.service';
import { Database } from './database';
import { LocalMailbox, Mailbox } from './mailbox';
import { code, email } from './contracts';
import { digest, SessionGuard } from './session';

@Module({
  imports: [
    ThrottlerModule.forRoot([
      { ttl: 60_000, limit: 120 },
      {
        name: 'verification',
        ttl: 60_000,
        limit: 10,
        setHeaders: false,
        skipIf: (ctx) =>
          ctx.getClass() !== AuthController ||
          !code.safeParse(ctx.switchToHttp().getRequest().body?.code).success,
        getTracker: (req) => digest(code.parse(req.body.code)),
      },
      {
        name: 'address',
        ttl: 60_000,
        limit: 10,
        setHeaders: false,
        skipIf: (ctx) =>
          ![AuthController, AdminLoginController].some((type) => type === ctx.getClass()) ||
          !email.safeParse(ctx.switchToHttp().getRequest().body?.email).success,
        getTracker: (req) => digest(email.parse(req.body.email)),
      },
    ]),
  ],
  controllers: [AuthController, AccountController],
  exports: [Database, SessionGuard],
  providers: [
    Database,
    SessionGuard,
    AuthService,
    AccountService,
    { provide: Mailbox, useClass: LocalMailbox },
  ],
})
export class AuthModule {}
