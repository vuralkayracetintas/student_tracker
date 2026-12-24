import { Controller, Get, Req, UseGuards } from '@nestjs/common';
import { ThrottlerGuard } from '@nestjs/throttler';
import { DatabaseConfigured } from '../auth/database';
import { AuthRequest, SessionGuard } from '../auth/session';
import { SubscriptionService } from './subscription.service';

@Controller('subscription')
@UseGuards(ThrottlerGuard, DatabaseConfigured, SessionGuard)
export class SubscriptionController {
  constructor(private readonly service: SubscriptionService) {}

  @Get()
  read(@Req() req: AuthRequest) {
    return this.service.read(req.principal);
  }
}
