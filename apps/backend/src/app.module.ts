import { LessonsModule } from './lessons/lessons.module';
import { Module } from '@nestjs/common';
import { AuthModule } from './auth/auth.module';
import { InvitationsModule } from './invitations/invitations.module';
import { StudentsModule } from './students/students.module';
import { HealthController } from './health/health.controller';

@Module({
  imports: [AuthModule, StudentsModule, InvitationsModule, LessonsModule],
  controllers: [HealthController],
})
export class AppModule {}
