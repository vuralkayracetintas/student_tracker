import { Controller, Get, Req, UseGuards } from '@nestjs/common';
import { ThrottlerGuard } from '@nestjs/throttler';
import { DatabaseConfigured } from '../auth/database';
import { AuthRequest, SessionGuard } from '../auth/session';
import { AgendaService } from './agenda.service';

@Controller('agenda')
@UseGuards(ThrottlerGuard, DatabaseConfigured, SessionGuard)
export class AgendaController {
  constructor(private readonly service: AgendaService) {}

  @Get()
  read(@Req() req: AuthRequest) {
    return this.service.read(req.principal);
  }
}
