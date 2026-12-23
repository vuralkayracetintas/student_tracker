import { Body, Controller, Get, Param, Post, Req, UseGuards } from '@nestjs/common';
import { ThrottlerGuard } from '@nestjs/throttler';
import { parse } from '../auth/contracts';
import { DatabaseConfigured } from '../auth/database';
import { AuthRequest, SessionGuard } from '../auth/session';
import { entryVersion } from '../classroom/contracts';
import { id } from '../lessons/contracts';
import * as c from './contracts';
import { LearningService } from './learning.service';

@Controller('learning')
@UseGuards(ThrottlerGuard, DatabaseConfigured, SessionGuard)
export class LearningController {
  constructor(private readonly service: LearningService) {}

  @Get()
  learners(@Req() req: AuthRequest) {
    return this.service.learners(req.principal);
  }

  @Get('students/:id')
  view(@Req() req: AuthRequest, @Param('id') item: string) {
    return this.service.view(req.principal, parse(id, item));
  }

  @Get('homework/:id/resource')
  resource(@Req() req: AuthRequest, @Param('id') item: string) {
    return this.service.resourceImage(req.principal, parse(id, item));
  }

  @Get('homework/:id/image/:version')
  image(@Req() req: AuthRequest, @Param('id') item: string, @Param('version') version: string) {
    return this.service.handInImage(req.principal, parse(id, item), parse(entryVersion, version));
  }

  @Post('homework/:id')
  handIn(@Req() req: AuthRequest, @Param('id') item: string, @Body() body: unknown) {
    return this.service.handIn(req.principal, parse(id, item), parse(c.handIn, body));
  }

  @Post('plan')
  add(@Req() req: AuthRequest, @Body() body: unknown) {
    return this.service.addPlan(req.principal, parse(c.planItem, body));
  }

  @Post('plan/:id')
  change(@Req() req: AuthRequest, @Param('id') item: string, @Body() body: unknown) {
    return this.service.changePlan(req.principal, parse(id, item), parse(c.planChange, body));
  }
}
