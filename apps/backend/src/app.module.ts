import { Module } from '@nestjs/common';
import { AuthModule } from './auth/auth.module';
import { InvitationsModule } from './invitations/invitations.module';
import { StudentsModule } from './students/students.module';
import { HealthController } from './health/health.controller';

@Module({
  imports: [AuthModule, StudentsModule, InvitationsModule],
  controllers: [HealthController],
})
export class AppModule {}
