-- CreateTable
CREATE TABLE "Invitation" (
    "id" UUID NOT NULL,
    "studentId" UUID NOT NULL,
    "role" "Role" NOT NULL,
    "email" VARCHAR(254) NOT NULL,
    "codeDigest" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "expiresAt" TIMESTAMP(3) NOT NULL,
    "acceptedAt" TIMESTAMP(3),
    "acceptedById" UUID,
    "revokedAt" TIMESTAMP(3),

    CONSTRAINT "Invitation_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "Invitation_codeDigest_key" ON "Invitation"("codeDigest");

-- CreateIndex
CREATE INDEX "Invitation_studentId_revokedAt_createdAt_idx" ON "Invitation"("studentId", "revokedAt", "createdAt");

-- CreateIndex
CREATE INDEX "Invitation_acceptedById_role_revokedAt_idx" ON "Invitation"("acceptedById", "role", "revokedAt");

-- AddForeignKey
ALTER TABLE "Invitation" ADD CONSTRAINT "Invitation_studentId_fkey" FOREIGN KEY ("studentId") REFERENCES "Student"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Invitation" ADD CONSTRAINT "Invitation_acceptedById_fkey" FOREIGN KEY ("acceptedById") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- Invitations cannot grant ownership, even on a direct write.
ALTER TABLE "Invitation" ADD CONSTRAINT "Invitation_target" CHECK ("role" IN ('student', 'guardian')),
    ADD CONSTRAINT "Invitation_acceptance" CHECK (("acceptedById" IS NULL) = ("acceptedAt" IS NULL));

CREATE UNIQUE INDEX "Invitation_active_account" ON "Invitation" ("studentId", "acceptedById")
    WHERE "revokedAt" IS NULL AND "acceptedAt" IS NOT NULL;
CREATE UNIQUE INDEX "Invitation_active_pupil" ON "Invitation" ("studentId")
    WHERE "revokedAt" IS NULL AND "acceptedAt" IS NOT NULL AND "role" = 'student';
