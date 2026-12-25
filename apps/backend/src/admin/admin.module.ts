import { Module } from '@nestjs/common';
import { AuthModule } from '../auth/auth.module';
import { AdminController } from './admin.controller';
import { AdminService } from './admin.service';
import { AdminLoginController } from './login.controller';
import { AdminLoginService } from './login.service';
import { AdminGuard } from './session';

@Module({
  imports: [AuthModule],
  controllers: [AdminLoginController, AdminController],
  providers: [AdminService, AdminLoginService, AdminGuard],
})
export class AdminModule {}
