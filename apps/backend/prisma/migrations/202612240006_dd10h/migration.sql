-- AlterTable
ALTER TABLE "Invitation" ADD COLUMN     "memberSeen" INTEGER NOT NULL DEFAULT 0,
ADD COLUMN     "teacherSeen" INTEGER NOT NULL DEFAULT 0;

-- CreateTable
CREATE TABLE "Message" (
    "id" UUID NOT NULL,
    "seq" SERIAL NOT NULL,
    "invitationId" UUID NOT NULL,
    "fromTeacher" BOOLEAN NOT NULL,
    "text" TEXT NOT NULL,
    "image" TEXT,
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "withdrawnAt" TIMESTAMPTZ(3),

    CONSTRAINT "Message_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "Message_seq_key" ON "Message"("seq");

-- CreateIndex
CREATE INDEX "Message_invitationId_seq_idx" ON "Message"("invitationId", "seq");

-- AddForeignKey
ALTER TABLE "Message" ADD CONSTRAINT "Message_invitationId_fkey" FOREIGN KEY ("invitationId") REFERENCES "Invitation"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

