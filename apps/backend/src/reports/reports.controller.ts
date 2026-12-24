import { Controller, Get, Param, Req, UseGuards } from '@nestjs/common';
import { ThrottlerGuard } from '@nestjs/throttler';
import { parse } from '../auth/contracts';
import { DatabaseConfigured } from '../auth/database';
import { AuthRequest, SessionGuard } from '../auth/session';
import { id } from '../lessons/contracts';
import { ReportsService } from './reports.service';

@Controller('reports')
@UseGuards(ThrottlerGuard, DatabaseConfigured, SessionGuard)
export class ReportsController {
  constructor(private readonly service: ReportsService) {}

  @Get('students/:id')
  report(@Req() req: AuthRequest, @Param('id') item: string) {
    return this.service.report(req.principal, parse(id, item));
  }
}
