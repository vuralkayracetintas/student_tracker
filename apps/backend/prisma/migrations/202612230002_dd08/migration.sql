-- AlterTable
ALTER TABLE "WorkEntry" ADD COLUMN "fromStudent" BOOLEAN NOT NULL DEFAULT false,
ADD COLUMN "image" TEXT,
ADD COLUMN "text" TEXT NOT NULL DEFAULT '';

-- Student content exists only on a hand-in made by the student.
ALTER TABLE "WorkEntry" ADD CONSTRAINT "student_hand_in" CHECK (
  ("fromStudent" AND "status" = 'submitted') OR
  (NOT "fromStudent" AND "text" = '' AND "image" IS NULL)
);

-- CreateIndex
CREATE UNIQUE INDEX "Recipient_workspaceId_studentId_id_key" ON "Recipient"("workspaceId", "studentId", "id");

-- CreateTable
CREATE TABLE "StudyItem" (
    "id" UUID NOT NULL,
    "workspaceId" UUID NOT NULL,
    "studentId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "title" VARCHAR(120) NOT NULL,
    "day" DATE NOT NULL,
    "done" BOOLEAN NOT NULL DEFAULT false,
    "recipientId" UUID,

    CONSTRAINT "StudyItem_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "StudyItem_studentId_userId_day_idx" ON "StudyItem"("studentId", "userId", "day");

-- AddForeignKey
ALTER TABLE "StudyItem" ADD CONSTRAINT "StudyItem_workspaceId_studentId_fkey" FOREIGN KEY ("workspaceId", "studentId") REFERENCES "Student"("workspaceId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "StudyItem" ADD CONSTRAINT "StudyItem_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "StudyItem" ADD CONSTRAINT "StudyItem_workspaceId_studentId_recipientId_fkey" FOREIGN KEY ("workspaceId", "studentId", "recipientId") REFERENCES "Recipient"("workspaceId", "studentId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;
