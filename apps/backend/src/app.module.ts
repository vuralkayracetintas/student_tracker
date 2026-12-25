import { AdminModule } from './admin/admin.module';
import { AgendaModule } from './agenda/agenda.module';
import { ClassroomModule } from './classroom/classroom.module';
import { FinanceModule } from './finance/finance.module';
import { LearningModule } from './learning/learning.module';
import { LessonsModule } from './lessons/lessons.module';
import { MessagesModule } from './messages/messages.module';
import { NotificationsModule } from './notifications/notifications.module';
import { ReportsModule } from './reports/reports.module';
import { Module } from '@nestjs/common';
import { AuthModule } from './auth/auth.module';
import { InvitationsModule } from './invitations/invitations.module';
import { SubscriptionModule } from './subscription/subscription.module';
import { SummariesModule } from './summaries/summaries.module';
import { StudentsModule } from './students/students.module';
import { HealthController } from './health/health.controller';

@Module({
  imports: [
    AuthModule,
    StudentsModule,
    InvitationsModule,
    LessonsModule,
    ClassroomModule,
    LearningModule,
    FinanceModule,
    NotificationsModule,
    MessagesModule,
    ReportsModule,
    SubscriptionModule,
    SummariesModule,
    AgendaModule,
    AdminModule,
  ],
  controllers: [HealthController],
})
export class AppModule {}
