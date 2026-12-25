import { Body, Controller, Get, HttpCode, Param, Post, Query, Req, UseGuards } from '@nestjs/common';
import { ThrottlerGuard } from '@nestjs/throttler';
import { parse } from '../auth/contracts';
import { DatabaseConfigured } from '../auth/database';
import { AdminService } from './admin.service';
import * as input from './contracts';
import { AdminGuard, AdminRequest } from './session';

@Controller('admin')
@UseGuards(ThrottlerGuard, DatabaseConfigured, AdminGuard)
export class AdminController {
  constructor(private readonly service: AdminService) {}

  @Get('me')
  me(@Req() req: AdminRequest) {
    return this.service.me(req.admin);
  }

  @Post('logout')
  @HttpCode(204)
  logout(@Req() req: AdminRequest) {
    return this.service.logout(req.admin);
  }

  @Get('overview')
  overview() {
    return this.service.overview();
  }

  @Get('audit')
  audit(@Query() query: unknown) {
    return this.service.audit(parse(input.auditQuery, query));
  }

  @Get('accounts')
  accounts(@Query() query: unknown) {
    return this.service.accounts(parse(input.accountQuery, query));
  }

  @Get('accounts/:id')
  account(@Param('id') id: string) {
    return this.service.account(parse(input.accountId, id));
  }

  @Post('accounts/:id/suspend')
  @HttpCode(200)
  suspend(@Req() req: AdminRequest, @Param('id') id: string, @Body() body: unknown) {
    return this.service.suspend(req.admin, parse(input.accountId, id), parse(input.reasoned, body).reason);
  }

  @Post('accounts/:id/restore')
  @HttpCode(200)
  restore(@Req() req: AdminRequest, @Param('id') id: string, @Body() body: unknown) {
    return this.service.restore(req.admin, parse(input.accountId, id), parse(input.reasoned, body).reason);
  }

  @Post('accounts/:id/gift')
  @HttpCode(200)
  gift(@Req() req: AdminRequest, @Param('id') id: string, @Body() body: unknown) {
    return this.service.gift(req.admin, parse(input.accountId, id), parse(input.giftInput, body));
  }

  @Post('accounts/:id/gift/revoke')
  @HttpCode(200)
  revokeGift(@Req() req: AdminRequest, @Param('id') id: string, @Body() body: unknown) {
    return this.service.revokeGift(req.admin, parse(input.accountId, id), parse(input.reasoned, body).reason);
  }
}
