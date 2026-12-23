import { Body, Controller, Get, Param, Post, Req, UseGuards } from '@nestjs/common';
import { ThrottlerGuard } from '@nestjs/throttler';
import { parse } from '../auth/contracts';
import { DatabaseConfigured } from '../auth/database';
import { AuthRequest, SessionGuard } from '../auth/session';
import { id } from '../lessons/contracts';
import * as c from './contracts';
import { ClassroomService } from './classroom.service';

@Controller('classroom')
@UseGuards(ThrottlerGuard, DatabaseConfigured, SessionGuard)
export class ClassroomController {
  constructor(private readonly service: ClassroomService) {}
  @Get()
  overview(@Req() req: AuthRequest) {
    return this.service.overview(req.principal);
  }
  @Get('materials/:id/image')
  image(@Req() req: AuthRequest, @Param('id') item: string) {
    return this.service.image(req.principal, parse(id, item));
  }
  @Get('recipients/:id/image/:version')
  handInImage(@Req() req: AuthRequest, @Param('id') item: string, @Param('version') version: string) {
    return this.service.handInImage(req.principal, parse(id, item), parse(c.entryVersion, version));
  }
  @Post('groups')
  create(@Req() req: AuthRequest, @Body() body: unknown) {
    return this.service.saveGroup(req.principal, parse(c.group, body));
  }
  @Post('groups/:id')
  edit(@Req() req: AuthRequest, @Param('id') item: string, @Body() body: unknown) {
    return this.service.saveGroup(req.principal, parse(c.editGroup, body), parse(id, item));
  }
  @Post('materials')
  add(@Req() req: AuthRequest, @Body() body: unknown) {
    return this.service.material(req.principal, parse(c.material, body));
  }
  @Post('assignments')
  assign(@Req() req: AuthRequest, @Body() body: unknown) {
    return this.service.assign(req.principal, parse(c.assignment, body));
  }
  @Post('recipients/:id')
  review(@Req() req: AuthRequest, @Param('id') item: string, @Body() body: unknown) {
    return this.service.review(req.principal, parse(id, item), parse(c.review, body));
  }
}
