CREATE TABLE "Student" (
    "id" UUID NOT NULL,
    "workspaceId" UUID NOT NULL,
    "requestId" VARCHAR(32) NOT NULL,
    "fullName" VARCHAR(120) NOT NULL,
    "searchName" TEXT NOT NULL,
    "subject" VARCHAR(80) NOT NULL,
    "grade" VARCHAR(40),
    "goal" VARCHAR(300),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "Student_pkey" PRIMARY KEY ("id"),
    CONSTRAINT "Student_workspaceId_fkey" FOREIGN KEY ("workspaceId") REFERENCES "Workspace"("id") ON DELETE RESTRICT ON UPDATE CASCADE
);
CREATE UNIQUE INDEX "Student_workspaceId_requestId_key" ON "Student"("workspaceId", "requestId");
CREATE INDEX "Student_workspaceId_createdAt_id_idx" ON "Student"("workspaceId", "createdAt", "id");
