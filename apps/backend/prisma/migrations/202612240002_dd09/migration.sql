-- CreateEnum
CREATE TYPE "LedgerKind" AS ENUM ('package', 'period', 'payment');

-- CreateEnum
CREATE TYPE "PaymentMethod" AS ENUM ('cash', 'transfer', 'card', 'other');

-- AlterTable
ALTER TABLE "Student" ADD COLUMN     "pricing" TEXT NOT NULL DEFAULT 'free',
ADD COLUMN     "rate" INTEGER NOT NULL DEFAULT 0;

-- CreateTable
CREATE TABLE "LedgerEntry" (
    "id" UUID NOT NULL,
    "workspaceId" UUID NOT NULL,
    "studentId" UUID NOT NULL,
    "kind" "LedgerKind" NOT NULL,
    "day" DATE NOT NULL,
    "title" VARCHAR(120) NOT NULL,
    "note" TEXT NOT NULL,
    "amount" INTEGER NOT NULL,
    "credits" INTEGER NOT NULL DEFAULT 0,
    "method" "PaymentMethod",
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "voidedAt" TIMESTAMPTZ(3),
    "voidReason" TEXT,

    CONSTRAINT "LedgerEntry_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "LedgerEntry_workspaceId_studentId_day_idx" ON "LedgerEntry"("workspaceId", "studentId", "day");

-- AddForeignKey
ALTER TABLE "LedgerEntry" ADD CONSTRAINT "LedgerEntry_workspaceId_studentId_fkey" FOREIGN KEY ("workspaceId", "studentId") REFERENCES "Student"("workspaceId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;


ALTER TABLE "Student" ADD CONSTRAINT "student_price" CHECK (
  "pricing" IN ('free', 'package', 'hourly', 'fixed') AND
  ("pricing" IN ('hourly', 'fixed')) = ("rate" > 0) AND "rate" >= 0
);
ALTER TABLE "LedgerEntry" ADD CONSTRAINT "ledger_values" CHECK (
  "amount" > 0 AND
  ("kind" = 'payment') = ("method" IS NOT NULL) AND
  ("kind" = 'package') = ("credits" > 0) AND "credits" >= 0 AND
  ("voidedAt" IS NULL) = ("voidReason" IS NULL)
);
