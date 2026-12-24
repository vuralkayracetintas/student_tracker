import { Body, Controller, Get, Param, Post, Query, Req, UseGuards } from '@nestjs/common';
import { ThrottlerGuard } from '@nestjs/throttler';
import { parse } from '../auth/contracts';
import { DatabaseConfigured } from '../auth/database';
import { AuthRequest, SessionGuard } from '../auth/session';
import { id } from '../lessons/contracts';
import * as c from './contracts';
import { MessagesService } from './messages.service';

@Controller('messages')
@UseGuards(ThrottlerGuard, DatabaseConfigured, SessionGuard)
export class MessagesController {
  constructor(private readonly service: MessagesService) {}

  @Get()
  threads(@Req() req: AuthRequest) {
    return this.service.threads(req.principal);
  }

  @Get(':id')
  read(@Req() req: AuthRequest, @Param('id') item: string, @Query() query: unknown) {
    return this.service.read(req.principal, parse(id, item), parse(c.page, query).before);
  }

  @Get(':id/:message/image')
  image(@Req() req: AuthRequest, @Param('id') item: string, @Param('message') message: string) {
    return this.service.image(req.principal, parse(id, item), parse(id, message));
  }

  @Post(':id')
  send(@Req() req: AuthRequest, @Param('id') item: string, @Body() body: unknown) {
    return this.service.send(req.principal, parse(id, item), parse(c.send, body));
  }

  @Post(':id/seen')
  seen(@Req() req: AuthRequest, @Param('id') item: string, @Body() body: unknown) {
    return this.service.seen(req.principal, parse(id, item), parse(c.seen, body).until);
  }

  @Post(':id/:message/withdraw')
  withdraw(
    @Req() req: AuthRequest,
    @Param('id') item: string,
    @Param('message') message: string,
    @Body() body: unknown,
  ) {
    parse(c.withdraw, body);
    return this.service.withdraw(req.principal, parse(id, item), parse(id, message));
  }
}
