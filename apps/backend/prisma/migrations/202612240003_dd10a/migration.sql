-- AlterTable
ALTER TABLE "Assignment" ADD COLUMN     "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP;

-- AlterTable
ALTER TABLE "LessonRequest" ADD COLUMN     "answeredAt" TIMESTAMPTZ(3),
ADD COLUMN     "answeredById" UUID,
ADD COLUMN     "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP;

-- CreateTable
CREATE TABLE "AlertSetting" (
    "workspaceId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "role" "Role" NOT NULL,
    "lessonLead" INTEGER DEFAULT 15,
    "homeworkLead" INTEGER DEFAULT 1440,
    "payments" BOOLEAN NOT NULL DEFAULT true,
    "requests" BOOLEAN NOT NULL DEFAULT true,
    "quietStart" INTEGER DEFAULT 1320,
    "quietEnd" INTEGER DEFAULT 480,
    "readAt" TIMESTAMPTZ(3),

    CONSTRAINT "AlertSetting_pkey" PRIMARY KEY ("workspaceId","userId","role")
);

-- AddForeignKey
ALTER TABLE "AlertSetting" ADD CONSTRAINT "AlertSetting_workspaceId_fkey" FOREIGN KEY ("workspaceId") REFERENCES "Workspace"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "AlertSetting" ADD CONSTRAINT "AlertSetting_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "AlertSetting" ADD CONSTRAINT "alert_setting_values" CHECK (
  "lessonLead" > 0 AND "homeworkLead" > 0 AND
  ("quietStart" IS NULL) = ("quietEnd" IS NULL) AND "quietStart" <> "quietEnd" AND
  "quietStart" BETWEEN 0 AND 1439 AND "quietEnd" BETWEEN 0 AND 1439
);
ALTER TABLE "LessonRequest" ADD CONSTRAINT "request_answer" CHECK (
  ("answeredAt" IS NULL) = ("answeredById" IS NULL)
);
