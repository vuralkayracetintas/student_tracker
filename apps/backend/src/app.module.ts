import { Module } from '@nestjs/common';
import { AuthModule } from './auth/auth.module';
import { StudentsModule } from './students/students.module';
import { HealthController } from './health/health.controller';

@Module({
  imports: [AuthModule, StudentsModule],
  controllers: [HealthController],
})
export class AppModule {}
