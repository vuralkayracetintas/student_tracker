import { Body, Controller, Get, HttpCode, Post, Put, Req, UseGuards } from '@nestjs/common';
import { ThrottlerGuard, Throttle } from '@nestjs/throttler';
import { AuthService } from './auth.service';
import { AccountService } from './account.service';
import { DatabaseConfigured } from './database';
import { AuthRequest, SessionGuard } from './session';
import {
  parse,
  credentials,
  verification,
  recovery,
  replacement,
  selection,
  workspace,
} from './contracts';

@Controller('auth')
@UseGuards(ThrottlerGuard, DatabaseConfigured)
@Throttle({ default: { limit: 10, ttl: 60_000 } })
export class AuthController {
  constructor(private readonly auth: AuthService) {}

  @Post('register')
  @HttpCode(202)
  register(@Body() body: unknown) {
    const { email, password } = parse(credentials, body);
    return this.auth.request(email, 'verify', password);
  }

  @Post('verify-email')
  @HttpCode(204)
  verify(@Body() body: unknown) {
    const { code, password } = parse(verification, body);
    return this.auth.complete(code, 'verify', password);
  }

  @Post('login')
  @HttpCode(200)
  login(@Body() body: unknown) {
    const { email, password } = parse(credentials, body);
    return this.auth.login(email, password);
  }

  @Post('password/forgot')
  @HttpCode(202)
  forgot(@Body() body: unknown) {
    return this.auth.request(parse(recovery, body).email, 'reset');
  }

  @Post('password/reset')
  @HttpCode(204)
  reset(@Body() body: unknown) {
    const { code, password } = parse(replacement, body);
    return this.auth.complete(code, 'reset', password);
  }
}

@Controller()
@UseGuards(ThrottlerGuard, DatabaseConfigured, SessionGuard)
export class AccountController {
  constructor(private readonly account: AccountService) {}

  @Get('me')
  me(@Req() req: AuthRequest) {
    return this.account.me(req.principal);
  }

  @Put('me/context')
  select(@Req() req: AuthRequest, @Body() body: unknown) {
    return this.account.select(req.principal, parse(selection, body));
  }

  @Post('workspaces')
  create(@Req() req: AuthRequest, @Body() body: unknown) {
    return this.account.create(req.principal, parse(workspace, body).name);
  }

  @Post('auth/logout')
  @HttpCode(204)
  logout(@Req() req: AuthRequest) {
    return this.account.logout(req.principal);
  }
}
