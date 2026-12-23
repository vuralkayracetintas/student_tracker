import { Module } from '@nestjs/common';
import { AuthModule } from '../auth/auth.module';
import { LearningController } from './learning.controller';
import { LearningService } from './learning.service';
import { PracticeController } from './practice.controller';
import { PracticeService } from './practice.service';

@Module({
  imports: [AuthModule],
  controllers: [LearningController, PracticeController],
  providers: [LearningService, PracticeService],
})
export class LearningModule {}
