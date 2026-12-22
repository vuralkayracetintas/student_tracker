import { Body, Controller, Get, HttpCode, Param, Post, Query, Req, UseGuards } from '@nestjs/common';
import { Throttle, ThrottlerGuard } from '@nestjs/throttler';
import { z } from 'zod';
import { parse } from '../auth/contracts';
import { DatabaseConfigured } from '../auth/database';
import { AuthRequest, SessionGuard } from '../auth/session';
import { studentId } from '../students/contracts';
import { redeem } from './code';
import { InvitationsService } from './invitations.service';
import { issue, revocation } from './contracts';

const path = 'students/:id/invitations';
const empty = z.strictObject({});

@Controller()
@UseGuards(ThrottlerGuard, DatabaseConfigured, SessionGuard)
export class InvitationsController {
  constructor(private readonly invitations: InvitationsService) {}

  @Get(path)
  list(@Req() req: AuthRequest, @Param('id') id: string, @Query() query: unknown) {
    parse(empty, query);
    return this.invitations.list(req.principal, parse(studentId, id));
  }

  @Post(path)
  create(@Req() req: AuthRequest, @Param('id') id: string, @Body() body: unknown) {
    return this.invitations.create(req.principal, parse(studentId, id), parse(issue, body));
  }

  @Post(path + '/:invitationId/revoke')
  @HttpCode(204)
  revoke(@Req() req: AuthRequest, @Param('id') id: string,
    @Param('invitationId') invitationId: string, @Body() body: unknown) {
    const { linked } = parse(revocation, body);
    return this.invitations.revoke(req.principal, parse(studentId, id), parse(z.uuid(), invitationId), linked);
  }

  @Post('invitations/preview')
  @Throttle({ default: { limit: 20, ttl: 60_000 } })
  @HttpCode(200)
  preview(@Req() req: AuthRequest, @Body() body: unknown) {
    return this.invitations.preview(req.principal, parse(redeem, body).code);
  }

  @Post('invitations/accept')
  @Throttle({ default: { limit: 20, ttl: 60_000 } })
  @HttpCode(204)
  accept(@Req() req: AuthRequest, @Body() body: unknown) {
    return this.invitations.accept(req.principal, parse(redeem, body).code);
  }
}
