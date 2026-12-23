import { Module } from '@nestjs/common';
import { AuthModule } from '../auth/auth.module';
import { ClassroomController } from './classroom.controller';
import { ClassroomService } from './classroom.service';

@Module({ imports: [AuthModule], controllers: [ClassroomController], providers: [ClassroomService] })
export class ClassroomModule {}
