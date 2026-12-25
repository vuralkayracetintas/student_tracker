import { Body, Controller, HttpCode, Post, UseGuards } from '@nestjs/common';
import { Throttle, ThrottlerGuard } from '@nestjs/throttler';
import { parse } from '../auth/contracts';
import { DatabaseConfigured } from '../auth/database';
import { login } from './contracts';
import { AdminLoginService } from './login.service';

@Controller('admin/login')
@UseGuards(ThrottlerGuard, DatabaseConfigured)
@Throttle({ default: { limit: 10, ttl: 60_000 } })
export class AdminLoginController {
  constructor(private readonly service: AdminLoginService) {}

  @Post()
  @HttpCode(200)
  login(@Body() body: unknown) {
    return this.service.login(parse(login, body));
  }
}
