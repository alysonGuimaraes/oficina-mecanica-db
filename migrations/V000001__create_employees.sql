-- Version 1: employee table.
CREATE TABLE "employees" (
    "Id" uuid NOT NULL,
    "CreatedAt" timestamptz NOT NULL,
    "UpdatedAt" timestamptz NULL,
    "Status" integer NOT NULL DEFAULT 1,
    "Name" varchar(150) NOT NULL,
    "Email" varchar(150) NOT NULL,
    "PasswordHash" text NOT NULL,
    "Role" integer NOT NULL,
    CONSTRAINT "PK_employees" PRIMARY KEY ("Id")
);

CREATE UNIQUE INDEX "IX_employees_Email" ON "employees" ("Email");

COMMENT ON COLUMN "employees"."Status" IS 'Enum: 0-INACTIVE, 1-ACTIVE';
COMMENT ON COLUMN "employees"."Role" IS 'Enum: 1-MECHANIC, 2-ATTENDANT';
