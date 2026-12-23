import { Body, Controller, Get, Param, Post, Query, Req, UseGuards } from '@nestjs/common';
import { ThrottlerGuard } from '@nestjs/throttler';
import { parse } from '../auth/contracts';
import { DatabaseConfigured } from '../auth/database';
import { AuthRequest, SessionGuard } from '../auth/session';
import * as c from './contracts';
import { LessonsService } from './lessons.service';

@Controller('lessons')
@UseGuards(ThrottlerGuard, DatabaseConfigured, SessionGuard)
export class LessonsController {
  constructor(private readonly service: LessonsService) {}

  @Get()
  list(@Req() req: AuthRequest, @Query() query: unknown) {
    const { from, until } = parse(c.range, query);
    return this.service.calendar(req.principal, new Date(from), until ? new Date(until) : undefined);
  }

  @Get(':id')
  get(@Req() req: AuthRequest, @Param('id') id: string) {
    return this.service.get(req.principal, parse(c.id, id));
  }

  @Get(':id/notes/:noteId/attachment')
  attachment(@Req() req: AuthRequest, @Param('id') id: string, @Param('noteId') noteId: string) {
    return this.service.attachment(req.principal, parse(c.id, id), parse(c.id, noteId));
  }

  @Post('')
  plan(@Req() req: AuthRequest, @Body() body: unknown) {
    return this.service.plan(req.principal, parse(c.plan, body));
  }

  @Post('hours')
  availability(@Req() req: AuthRequest, @Body() body: unknown) {
    return this.service.hours(req.principal, parse(c.availability, body));
  }

  @Post('requests')
  request(@Req() req: AuthRequest, @Body() body: unknown) {
    return this.service.request(req.principal, parse(c.request, body));
  }

  @Post('requests/:id')
  answer(@Req() req: AuthRequest, @Param('id') id: string, @Body() body: unknown) {
    return this.service.answer(req.principal, parse(c.id, id), parse(c.answer, body));
  }

  @Post(':id/transition')
  transition(@Req() req: AuthRequest, @Param('id') id: string, @Body() body: unknown) {
    return this.service.mutate(req.principal, parse(c.id, id), parse(c.transition, body));
  }

  @Post(':id/notes')
  note(@Req() req: AuthRequest, @Param('id') id: string, @Body() body: unknown) {
    return this.service.mutate(req.principal, parse(c.id, id), parse(c.note, body));
  }

  @Post(':id/attendance')
  attendance(@Req() req: AuthRequest, @Param('id') id: string, @Body() body: unknown) {
    return this.service.attendance(req.principal, parse(c.id, id), parse(c.attendance, body));
  }

  @Post(':id/complete')
  complete(@Req() req: AuthRequest, @Param('id') id: string, @Body() body: unknown) {
    return this.service.mutate(req.principal, parse(c.id, id), parse(c.complete, body));
  }

  @Post(':id/correct')
  correct(@Req() req: AuthRequest, @Param('id') id: string, @Body() body: unknown) {
    return this.service.mutate(req.principal, parse(c.id, id), parse(c.correct, body));
  }
}
