import { Body, Controller, Get, Param, Post, Req, UseGuards } from '@nestjs/common';
import { ThrottlerGuard } from '@nestjs/throttler';
import { parse } from '../auth/contracts';
import { DatabaseConfigured } from '../auth/database';
import { AuthRequest, SessionGuard } from '../auth/session';
import { id } from '../lessons/contracts';
import * as c from './contracts';
import { PracticeService } from './practice.service';

@Controller('learning')
@UseGuards(ThrottlerGuard, DatabaseConfigured, SessionGuard)
export class PracticeController {
  constructor(private readonly service: PracticeService) {}

  @Post('focus')
  start(@Req() req: AuthRequest, @Body() body: unknown) {
    return this.service.startFocus(req.principal, parse(c.focusStart, body));
  }

  // Declared before focus/:id so that "plan" is not read as an id.
  @Post('focus/plan')
  plan(@Req() req: AuthRequest, @Body() body: unknown) {
    return this.service.setFocus(req.principal, parse(c.focusPlan, body));
  }

  @Post('focus/:id')
  focus(@Req() req: AuthRequest, @Param('id') item: string, @Body() body: unknown) {
    return this.service.changeFocus(req.principal, parse(id, item), parse(c.focusChange, body));
  }

  @Post('mistakes')
  addMistake(@Req() req: AuthRequest, @Body() body: unknown) {
    return this.service.addMistake(req.principal, parse(c.mistake, body));
  }

  @Post('mistakes/:id')
  mistake(@Req() req: AuthRequest, @Param('id') item: string, @Body() body: unknown) {
    return this.service.changeMistake(req.principal, parse(id, item), parse(c.mistakeChange, body));
  }

  @Get('mistakes/:id/image')
  image(@Req() req: AuthRequest, @Param('id') item: string) {
    return this.service.mistakeImage(req.principal, parse(id, item));
  }

  @Post('exams')
  addExam(@Req() req: AuthRequest, @Body() body: unknown) {
    return this.service.addExam(req.principal, parse(c.exam, body));
  }

  @Post('exams/:id')
  exam(@Req() req: AuthRequest, @Param('id') item: string, @Body() body: unknown) {
    return this.service.removeExam(req.principal, parse(id, item), parse(c.examRemoval, body));
  }
}
