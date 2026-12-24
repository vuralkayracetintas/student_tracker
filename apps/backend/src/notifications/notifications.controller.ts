import { Body, Controller, Get, Post, Req, UseGuards } from '@nestjs/common';
import { ThrottlerGuard } from '@nestjs/throttler';
import { parse } from '../auth/contracts';
import { DatabaseConfigured } from '../auth/database';
import { AuthRequest, SessionGuard } from '../auth/session';
import * as c from './contracts';
import { NotificationsService } from './notifications.service';

@Controller('notifications')
@UseGuards(ThrottlerGuard, DatabaseConfigured, SessionGuard)
export class NotificationsController {
  constructor(private readonly service: NotificationsService) {}

  @Get()
  list(@Req() req: AuthRequest) {
    return this.service.list(req.principal);
  }

  @Post('settings')
  settings(@Req() req: AuthRequest, @Body() body: unknown) {
    return this.service.save(req.principal, parse(c.settings, body));
  }

  @Post('read')
  read(@Req() req: AuthRequest, @Body() body: unknown) {
    return this.service.read(req.principal, parse(c.read, body));
  }
}
