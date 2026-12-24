import { Body, Controller, Get, Param, Post, Req, UseGuards } from '@nestjs/common';
import { ThrottlerGuard } from '@nestjs/throttler';
import { parse } from '../auth/contracts';
import { DatabaseConfigured } from '../auth/database';
import { AuthRequest, SessionGuard } from '../auth/session';
import { id } from '../lessons/contracts';
import * as c from './contracts';
import { FinanceService } from './finance.service';

@Controller('finance')
@UseGuards(ThrottlerGuard, DatabaseConfigured, SessionGuard)
export class FinanceController {
  constructor(private readonly service: FinanceService) {}

  @Get()
  overview(@Req() req: AuthRequest) {
    return this.service.overview(req.principal);
  }

  @Get('students/:id')
  statement(@Req() req: AuthRequest, @Param('id') item: string) {
    return this.service.statement(req.principal, parse(id, item));
  }

  @Post('students/:id/price')
  price(@Req() req: AuthRequest, @Param('id') item: string, @Body() body: unknown) {
    return this.service.setPrice(req.principal, parse(id, item), parse(c.studentPrice, body));
  }

  @Post('entries')
  add(@Req() req: AuthRequest, @Body() body: unknown) {
    return this.service.add(req.principal, parse(c.entry, body));
  }

  @Post('entries/:id/void')
  cancel(@Req() req: AuthRequest, @Param('id') item: string, @Body() body: unknown) {
    return this.service.cancel(req.principal, parse(id, item), parse(c.cancellation, body));
  }
}
