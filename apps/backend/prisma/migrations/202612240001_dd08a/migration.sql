-- CreateTable
CREATE TABLE "FocusPlan" (
    "workspaceId" UUID NOT NULL,
    "studentId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "minutes" INTEGER NOT NULL,
    "breakMinutes" INTEGER NOT NULL,
    "goal" INTEGER NOT NULL,

    CONSTRAINT "FocusPlan_pkey" PRIMARY KEY ("studentId","userId")
);

-- CreateTable
CREATE TABLE "FocusSession" (
    "id" UUID NOT NULL,
    "workspaceId" UUID NOT NULL,
    "studentId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "recipientId" UUID,
    "minutes" INTEGER NOT NULL,
    "startedAt" TIMESTAMPTZ(3) NOT NULL,
    "runningSince" TIMESTAMPTZ(3),
    "elapsedMs" INTEGER NOT NULL DEFAULT 0,
    "endedAt" TIMESTAMPTZ(3),

    CONSTRAINT "FocusSession_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Mistake" (
    "id" UUID NOT NULL,
    "workspaceId" UUID NOT NULL,
    "studentId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "recipientId" UUID,
    "title" VARCHAR(120) NOT NULL,
    "text" TEXT NOT NULL,
    "image" TEXT,
    "solved" BOOLEAN NOT NULL DEFAULT false,
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Mistake_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "PracticeExam" (
    "id" UUID NOT NULL,
    "workspaceId" UUID NOT NULL,
    "studentId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "title" VARCHAR(120) NOT NULL,
    "day" DATE NOT NULL,
    "correct" INTEGER NOT NULL,
    "wrong" INTEGER NOT NULL,
    "blank" INTEGER NOT NULL,
    "penalty" INTEGER NOT NULL,

    CONSTRAINT "PracticeExam_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "FocusSession_studentId_userId_startedAt_idx" ON "FocusSession"("studentId", "userId", "startedAt");

-- CreateIndex
CREATE INDEX "Mistake_studentId_userId_createdAt_idx" ON "Mistake"("studentId", "userId", "createdAt");

-- CreateIndex
CREATE INDEX "PracticeExam_studentId_userId_day_idx" ON "PracticeExam"("studentId", "userId", "day");

-- AddForeignKey
ALTER TABLE "FocusPlan" ADD CONSTRAINT "FocusPlan_workspaceId_studentId_fkey" FOREIGN KEY ("workspaceId", "studentId") REFERENCES "Student"("workspaceId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "FocusPlan" ADD CONSTRAINT "FocusPlan_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "FocusSession" ADD CONSTRAINT "FocusSession_workspaceId_studentId_fkey" FOREIGN KEY ("workspaceId", "studentId") REFERENCES "Student"("workspaceId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "FocusSession" ADD CONSTRAINT "FocusSession_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "FocusSession" ADD CONSTRAINT "FocusSession_workspaceId_studentId_recipientId_fkey" FOREIGN KEY ("workspaceId", "studentId", "recipientId") REFERENCES "Recipient"("workspaceId", "studentId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Mistake" ADD CONSTRAINT "Mistake_workspaceId_studentId_fkey" FOREIGN KEY ("workspaceId", "studentId") REFERENCES "Student"("workspaceId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Mistake" ADD CONSTRAINT "Mistake_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Mistake" ADD CONSTRAINT "Mistake_workspaceId_studentId_recipientId_fkey" FOREIGN KEY ("workspaceId", "studentId", "recipientId") REFERENCES "Recipient"("workspaceId", "studentId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PracticeExam" ADD CONSTRAINT "PracticeExam_workspaceId_studentId_fkey" FOREIGN KEY ("workspaceId", "studentId") REFERENCES "Student"("workspaceId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PracticeExam" ADD CONSTRAINT "PracticeExam_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- Checks the server also enforces. An ended session has at least one minute and no running clock.
ALTER TABLE "FocusPlan" ADD CONSTRAINT "focus_plan_range" CHECK (
  "minutes" BETWEEN 1 AND 180 AND "breakMinutes" BETWEEN 1 AND 60 AND "goal" BETWEEN 5 AND 720
);
ALTER TABLE "FocusSession" ADD CONSTRAINT "focus_time" CHECK (
  "minutes" BETWEEN 1 AND 180 AND "elapsedMs" BETWEEN 0 AND "minutes" * 60000 AND
  ("endedAt" IS NULL OR ("runningSince" IS NULL AND "elapsedMs" >= 60000))
);
ALTER TABLE "PracticeExam" ADD CONSTRAINT "exam_counts" CHECK (
  "correct" >= 0 AND "wrong" >= 0 AND "blank" >= 0 AND
  "correct" + "wrong" + "blank" > 0 AND "penalty" IN (0, 3, 4)
);
