-- CreateTable
CREATE TABLE "LessonSummary" (
    "lessonId" UUID NOT NULL,
    "version" INTEGER NOT NULL,
    "evaluation" TEXT NOT NULL,
    "practice" TEXT NOT NULL,
    "visibility" "LessonVisibility" NOT NULL DEFAULT 'private',

    CONSTRAINT "LessonSummary_pkey" PRIMARY KEY ("lessonId")
);

-- AddForeignKey
ALTER TABLE "LessonSummary" ADD CONSTRAINT "LessonSummary_lessonId_fkey" FOREIGN KEY ("lessonId") REFERENCES "Lesson"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
