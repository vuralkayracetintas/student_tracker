import { Body, Controller, Get, Param, Post, Query, Req, UseGuards } from '@nestjs/common';
import { ThrottlerGuard } from '@nestjs/throttler';
import { parse } from '../auth/contracts';
import { DatabaseConfigured } from '../auth/database';
import { AuthRequest, SessionGuard } from '../auth/session';
import { studentId, studentInput, studentQuery } from './contracts';
import { StudentsService } from './students.service';

@Controller('students')
@UseGuards(ThrottlerGuard, DatabaseConfigured, SessionGuard)
export class StudentsController {
  constructor(private readonly students: StudentsService) {}

  @Post()
  create(@Req() req: AuthRequest, @Body() body: unknown) {
    return this.students.create(req.principal, parse(studentInput, body));
  }

  @Get()
  list(@Req() req: AuthRequest, @Query() query: unknown) {
    return this.students.list(req.principal, parse(studentQuery, query));
  }

  @Get(':id')
  get(@Req() req: AuthRequest, @Param('id') id: string) {
    return this.students.get(req.principal, parse(studentId, id));
  }
}
