-- CreateEnum
CREATE TYPE "MaterialKind" AS ENUM ('resource', 'template', 'file');

-- CreateEnum
CREATE TYPE "WorkStatus" AS ENUM ('assigned', 'submitted', 'revise', 'completed');

-- AlterTable
ALTER TABLE "Lesson" ADD COLUMN "groupSubject" TEXT, ADD COLUMN     "groupName" TEXT,
ADD COLUMN     "meetingId" UUID,
ADD COLUMN     "primaryRow" BOOLEAN NOT NULL DEFAULT true;

-- CreateTable
CREATE TABLE "StudyGroup" (
    "id" UUID NOT NULL,
    "workspaceId" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "subject" TEXT NOT NULL,
    "version" INTEGER NOT NULL DEFAULT 0,

    CONSTRAINT "StudyGroup_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "GroupMember" (
    "workspaceId" UUID NOT NULL,
    "groupId" UUID NOT NULL,
    "studentId" UUID NOT NULL,

    CONSTRAINT "GroupMember_pkey" PRIMARY KEY ("groupId","studentId")
);

-- CreateTable
CREATE TABLE "Material" (
    "id" UUID NOT NULL,
    "workspaceId" UUID NOT NULL,
    "studentId" UUID,
    "kind" "MaterialKind" NOT NULL,
    "title" TEXT NOT NULL,
    "text" TEXT NOT NULL,
    "url" TEXT NOT NULL,
    "image" TEXT,
    "type" TEXT NOT NULL,
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Material_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Assignment" (
    "id" UUID NOT NULL,
    "workspaceId" UUID NOT NULL,
    "title" TEXT NOT NULL,
    "text" TEXT NOT NULL,
    "type" TEXT NOT NULL,
    "materialId" UUID,
    "dueAt" TIMESTAMPTZ(3) NOT NULL,
    "groupName" TEXT,

    CONSTRAINT "Assignment_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Recipient" (
    "id" UUID NOT NULL,
    "workspaceId" UUID NOT NULL,
    "assignmentId" UUID NOT NULL,
    "studentId" UUID NOT NULL,
    "version" INTEGER NOT NULL DEFAULT 0,
    "status" "WorkStatus" NOT NULL DEFAULT 'assigned',
    "submittedAt" TIMESTAMPTZ(3),

    CONSTRAINT "Recipient_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "WorkEntry" (
    "recipientId" UUID NOT NULL,
    "version" INTEGER NOT NULL,
    "status" "WorkStatus" NOT NULL,
    "feedback" TEXT NOT NULL,
    "correct" INTEGER,
    "wrong" INTEGER,
    "blank" INTEGER,
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "WorkEntry_pkey" PRIMARY KEY ("recipientId","version")
);

-- CreateIndex
CREATE UNIQUE INDEX "StudyGroup_workspaceId_id_key" ON "StudyGroup"("workspaceId", "id");

-- CreateIndex
CREATE INDEX "Material_workspaceId_studentId_kind_idx" ON "Material"("workspaceId", "studentId", "kind");

-- CreateIndex
CREATE UNIQUE INDEX "Material_workspaceId_id_key" ON "Material"("workspaceId", "id");

-- CreateIndex
CREATE INDEX "Assignment_workspaceId_dueAt_idx" ON "Assignment"("workspaceId", "dueAt");

-- CreateIndex
CREATE UNIQUE INDEX "Assignment_workspaceId_id_key" ON "Assignment"("workspaceId", "id");

-- CreateIndex
CREATE INDEX "Recipient_workspaceId_studentId_idx" ON "Recipient"("workspaceId", "studentId");

-- CreateIndex
CREATE UNIQUE INDEX "Recipient_assignmentId_studentId_key" ON "Recipient"("assignmentId", "studentId");

-- CreateIndex
CREATE UNIQUE INDEX "Lesson_meetingId_studentId_key" ON "Lesson"("meetingId", "studentId");

-- AddForeignKey
ALTER TABLE "StudyGroup" ADD CONSTRAINT "StudyGroup_workspaceId_fkey" FOREIGN KEY ("workspaceId") REFERENCES "Workspace"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "GroupMember" ADD CONSTRAINT "GroupMember_workspaceId_groupId_fkey" FOREIGN KEY ("workspaceId", "groupId") REFERENCES "StudyGroup"("workspaceId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "GroupMember" ADD CONSTRAINT "GroupMember_workspaceId_studentId_fkey" FOREIGN KEY ("workspaceId", "studentId") REFERENCES "Student"("workspaceId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Material" ADD CONSTRAINT "Material_workspaceId_fkey" FOREIGN KEY ("workspaceId") REFERENCES "Workspace"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Material" ADD CONSTRAINT "Material_workspaceId_studentId_fkey" FOREIGN KEY ("workspaceId", "studentId") REFERENCES "Student"("workspaceId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Assignment" ADD CONSTRAINT "Assignment_workspaceId_fkey" FOREIGN KEY ("workspaceId") REFERENCES "Workspace"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Assignment" ADD CONSTRAINT "Assignment_workspaceId_materialId_fkey" FOREIGN KEY ("workspaceId", "materialId") REFERENCES "Material"("workspaceId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Recipient" ADD CONSTRAINT "Recipient_workspaceId_assignmentId_fkey" FOREIGN KEY ("workspaceId", "assignmentId") REFERENCES "Assignment"("workspaceId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Recipient" ADD CONSTRAINT "Recipient_workspaceId_studentId_fkey" FOREIGN KEY ("workspaceId", "studentId") REFERENCES "Student"("workspaceId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "WorkEntry" ADD CONSTRAINT "WorkEntry_recipientId_fkey" FOREIGN KEY ("recipientId") REFERENCES "Recipient"("id") ON DELETE RESTRICT ON UPDATE CASCADE;


-- Each group meeting has exactly one calendar representative selected at creation.
CREATE UNIQUE INDEX "one_calendar_row" ON "Lesson" ("meetingId") WHERE "primaryRow";
ALTER TABLE "Lesson" ADD CONSTRAINT "lesson_meeting" CHECK (
  ("meetingId" IS NULL AND "groupName" IS NULL AND "primaryRow") OR
  ("meetingId" IS NOT NULL AND "groupName" IS NOT NULL AND "primaryRow" = ("id" = "meetingId"))
);
CREATE UNIQUE INDEX "one_active_meeting" ON "Lesson" ("workspaceId") WHERE "status" = 'active' AND "primaryRow";
DROP INDEX "one_active_per_workspace";
ALTER TABLE "Material" ADD CONSTRAINT "file_owner" CHECK (("kind" = 'file') = ("studentId" IS NOT NULL));

ALTER TABLE "Recipient" ADD COLUMN "lessonId" UUID;
CREATE INDEX "Recipient_lessonId_idx" ON "Recipient"("lessonId");
CREATE UNIQUE INDEX "Lesson_workspaceId_studentId_id_key" ON "Lesson"("workspaceId","studentId","id");
ALTER TABLE "Recipient" ADD CONSTRAINT "Recipient_workspaceId_studentId_lessonId_fkey"
  FOREIGN KEY ("workspaceId","studentId","lessonId") REFERENCES "Lesson"("workspaceId","studentId","id")
  ON DELETE RESTRICT ON UPDATE CASCADE;
