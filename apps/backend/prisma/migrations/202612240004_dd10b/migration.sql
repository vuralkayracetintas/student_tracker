-- CreateEnum
CREATE TYPE "Plan" AS ENUM ('monthly', 'yearly');

-- CreateTable
CREATE TABLE "Subscription" (
    "userId" UUID NOT NULL,
    "plan" "Plan" NOT NULL,
    "startsAt" TIMESTAMPTZ(3) NOT NULL,
    "endsAt" TIMESTAMPTZ(3) NOT NULL,
    "renews" BOOLEAN NOT NULL DEFAULT true,

    CONSTRAINT "Subscription_pkey" PRIMARY KEY ("userId")
);

-- AddForeignKey
ALTER TABLE "Subscription" ADD CONSTRAINT "Subscription_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "Subscription" ADD CONSTRAINT "subscription_period" CHECK ("endsAt" > "startsAt");
