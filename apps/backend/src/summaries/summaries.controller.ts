import { Body, Controller, Get, Param, Post, Req, UseGuards } from '@nestjs/common';
import { ThrottlerGuard } from '@nestjs/throttler';
import { parse } from '../auth/contracts';
import { DatabaseConfigured } from '../auth/database';
import { AuthRequest, SessionGuard } from '../auth/session';
import { id } from '../lessons/contracts';
import { summaryChange } from './contracts';
import { SummariesService } from './summaries.service';

@Controller('lessons/:id/summary')
@UseGuards(ThrottlerGuard, DatabaseConfigured, SessionGuard)
export class SummariesController {
  constructor(private readonly service: SummariesService) {}

  @Get()
  read(@Req() req: AuthRequest, @Param('id') item: string) {
    return this.service.read(req.principal, parse(id, item));
  }

  @Post()
  change(@Req() req: AuthRequest, @Param('id') item: string, @Body() body: unknown) {
    return this.service.change(req.principal, parse(id, item), parse(summaryChange, body));
  }
}
