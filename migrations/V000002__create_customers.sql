-- Version 2: customer table.
CREATE TABLE "customers" (
    "Id" uuid NOT NULL,
    "CreatedAt" timestamptz NOT NULL,
    "UpdatedAt" timestamptz NULL,
    "Status" integer NOT NULL DEFAULT 1,
    "Name" varchar(150) NOT NULL,
    "Document" varchar(14) NOT NULL,
    "DocumentType" integer NOT NULL,
    "Email" varchar(150) NOT NULL,
    "Ddd" varchar(2) NOT NULL,
    "PhoneNumber" varchar(9) NOT NULL,
    CONSTRAINT "PK_customers" PRIMARY KEY ("Id")
);

CREATE UNIQUE INDEX "IX_customers_Document" ON "customers" ("Document");
CREATE UNIQUE INDEX "IX_customers_Email" ON "customers" ("Email");

COMMENT ON COLUMN "customers"."Status" IS 'Enum: 0-INACTIVE, 1-ACTIVE';
COMMENT ON COLUMN "customers"."DocumentType" IS 'Enum: 1-CPF, 2-CNPJ';
