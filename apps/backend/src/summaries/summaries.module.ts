import { Module } from '@nestjs/common';
import { AuthModule } from '../auth/auth.module';
import { SummariesController } from './summaries.controller';
import { SummariesService } from './summaries.service';

@Module({ imports: [AuthModule], controllers: [SummariesController], providers: [SummariesService] })
export class SummariesModule {}
