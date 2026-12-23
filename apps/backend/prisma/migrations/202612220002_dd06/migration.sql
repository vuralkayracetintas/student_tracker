-- CreateEnum
CREATE TYPE "LessonStatus" AS ENUM ('planned', 'active', 'completed', 'postponed', 'cancelled');

-- CreateEnum
CREATE TYPE "LessonVisibility" AS ENUM ('private', 'student', 'guardian', 'both');

-- CreateEnum
CREATE TYPE "RequestStatus" AS ENUM ('pending', 'proposed', 'accepted', 'rejected');

-- AlterTable
ALTER TABLE "Student" ADD COLUMN     "packageCredits" INTEGER NOT NULL DEFAULT 0;

-- CreateTable
CREATE TABLE "Lesson" (
    "id" UUID NOT NULL,
    "workspaceId" UUID NOT NULL,
    "studentId" UUID NOT NULL,
    "seriesId" UUID,
    "originalId" UUID,
    "startsAt" TIMESTAMPTZ(3) NOT NULL,
    "endsAt" TIMESTAMPTZ(3) NOT NULL,
    "zone" TEXT NOT NULL,
    "location" TEXT NOT NULL,
    "online" BOOLEAN NOT NULL,
    "pricing" TEXT NOT NULL,
    "rate" INTEGER NOT NULL,
    "status" "LessonStatus" NOT NULL DEFAULT 'planned',
    "runningSince" TIMESTAMPTZ(3),
    "elapsedMs" BIGINT NOT NULL DEFAULT 0,
    "version" INTEGER NOT NULL DEFAULT 0,

    CONSTRAINT "Lesson_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "LessonNote" (
    "id" UUID NOT NULL,
    "lessonId" UUID NOT NULL,
    "text" TEXT NOT NULL,
    "visibility" "LessonVisibility" NOT NULL DEFAULT 'private',
    "attachment" TEXT,
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "LessonNote_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "LessonRevision" (
    "lessonId" UUID NOT NULL,
    "version" INTEGER NOT NULL,
    "attended" BOOLEAN NOT NULL,
    "billable" BOOLEAN NOT NULL,
    "seconds" INTEGER NOT NULL,
    "topic" TEXT NOT NULL,
    "evaluation" TEXT NOT NULL,
    "goal" TEXT NOT NULL,
    "reason" TEXT,
    "amount" BIGINT NOT NULL,
    "credits" INTEGER NOT NULL,
    "reverseAmount" BIGINT NOT NULL,
    "reverseCredits" INTEGER NOT NULL,
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "LessonRevision_pkey" PRIMARY KEY ("lessonId","version")
);

-- CreateTable
CREATE TABLE "LessonCommand" (
    "workspaceId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "key" UUID NOT NULL,
    "fingerprint" TEXT NOT NULL,
    "resultId" UUID NOT NULL,
    "event" TEXT NOT NULL,
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "notifiedAt" TIMESTAMPTZ(3),

    CONSTRAINT "LessonCommand_pkey" PRIMARY KEY ("workspaceId","userId","key")
);

-- CreateTable
CREATE TABLE "Availability" (
    "workspaceId" UUID NOT NULL,
    "zone" TEXT NOT NULL,
    "weekdays" INTEGER[],
    "start" INTEGER NOT NULL,
    "end" INTEGER NOT NULL,
    "gap" INTEGER NOT NULL,
    "holidays" TEXT[],

    CONSTRAINT "Availability_pkey" PRIMARY KEY ("workspaceId")
);

-- CreateTable
CREATE TABLE "LessonRequest" (
    "id" UUID NOT NULL,
    "workspaceId" UUID NOT NULL,
    "studentId" UUID NOT NULL,
    "authorId" UUID NOT NULL,
    "startsAt" TIMESTAMPTZ(3) NOT NULL,
    "minutes" INTEGER NOT NULL,
    "zone" TEXT NOT NULL,
    "status" "RequestStatus" NOT NULL DEFAULT 'pending',

    CONSTRAINT "LessonRequest_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "Lesson_originalId_key" ON "Lesson"("originalId");

-- CreateIndex
CREATE INDEX "Lesson_workspaceId_startsAt_idx" ON "Lesson"("workspaceId", "startsAt");

-- CreateIndex
CREATE INDEX "Lesson_studentId_startsAt_idx" ON "Lesson"("studentId", "startsAt");

-- CreateIndex
CREATE INDEX "Lesson_workspaceId_seriesId_idx" ON "Lesson"("workspaceId", "seriesId");

-- CreateIndex
CREATE INDEX "LessonNote_lessonId_createdAt_idx" ON "LessonNote"("lessonId", "createdAt");

-- CreateIndex
CREATE INDEX "LessonRequest_workspaceId_status_idx" ON "LessonRequest"("workspaceId", "status");

-- CreateIndex
CREATE UNIQUE INDEX "Student_workspaceId_id_key" ON "Student"("workspaceId", "id");

-- AddForeignKey
ALTER TABLE "Lesson" ADD CONSTRAINT "Lesson_workspaceId_studentId_fkey" FOREIGN KEY ("workspaceId", "studentId") REFERENCES "Student"("workspaceId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Lesson" ADD CONSTRAINT "Lesson_originalId_fkey" FOREIGN KEY ("originalId") REFERENCES "Lesson"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "LessonNote" ADD CONSTRAINT "LessonNote_lessonId_fkey" FOREIGN KEY ("lessonId") REFERENCES "Lesson"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "LessonRevision" ADD CONSTRAINT "LessonRevision_lessonId_fkey" FOREIGN KEY ("lessonId") REFERENCES "Lesson"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "LessonCommand" ADD CONSTRAINT "LessonCommand_workspaceId_fkey" FOREIGN KEY ("workspaceId") REFERENCES "Workspace"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Availability" ADD CONSTRAINT "Availability_workspaceId_fkey" FOREIGN KEY ("workspaceId") REFERENCES "Workspace"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "LessonRequest" ADD CONSTRAINT "LessonRequest_workspaceId_studentId_fkey" FOREIGN KEY ("workspaceId", "studentId") REFERENCES "Student"("workspaceId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;


ALTER TABLE "Student" ADD CONSTRAINT "student_credits" CHECK ("packageCredits" >= 0);
ALTER TABLE "Lesson" ADD CONSTRAINT "lesson_interval" CHECK ("startsAt" < "endsAt");
CREATE UNIQUE INDEX "one_active_per_workspace" ON "Lesson" ("workspaceId") WHERE "status" = 'active';

ALTER TABLE "Lesson" ADD CONSTRAINT "lesson_price" CHECK (
  ("pricing" IN ('package', 'free') AND "rate" = 0) OR
  ("pricing" IN ('hourly', 'fixed') AND "rate" BETWEEN 1 AND 100000000)
);
