-- Version 4: service catalog.
CREATE TABLE "services" (
    "Id" uuid NOT NULL,
    "CreatedAt" timestamptz NOT NULL,
    "UpdatedAt" timestamptz NULL,
    "Status" integer NOT NULL DEFAULT 1,
    "Name" varchar(150) NOT NULL,
    "Description" varchar(500) NULL,
    "Price" numeric(10,2) NOT NULL,
    CONSTRAINT "PK_services" PRIMARY KEY ("Id")
);

CREATE UNIQUE INDEX "IX_services_Name" ON "services" ("Name");

ALTER TABLE "services" ADD CONSTRAINT "CK_services_Price" CHECK ("Price" > 0);

COMMENT ON COLUMN "services"."Status" IS 'Enum: 0-INACTIVE, 1-ACTIVE';
