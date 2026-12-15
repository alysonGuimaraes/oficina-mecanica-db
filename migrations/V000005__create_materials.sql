-- Version 5: material catalog and stock balance.
CREATE TABLE "materials" (
    "Id" uuid NOT NULL,
    "CreatedAt" timestamptz NOT NULL,
    "UpdatedAt" timestamptz NULL,
    "Status" integer NOT NULL DEFAULT 1,
    "Name" varchar(150) NOT NULL,
    "Description" varchar(500) NULL,
    "Price" numeric(10,2) NOT NULL,
    "StockQuantity" integer NOT NULL,
    "StockMinimum" integer NOT NULL,
    CONSTRAINT "PK_materials" PRIMARY KEY ("Id")
);

CREATE UNIQUE INDEX "IX_materials_Name" ON "materials" ("Name");

ALTER TABLE "materials" ADD CONSTRAINT "CK_materials_Price" CHECK ("Price" >= 0);
ALTER TABLE "materials" ADD CONSTRAINT "CK_materials_StockQuantity" CHECK ("StockQuantity" >= 0);
ALTER TABLE "materials" ADD CONSTRAINT "CK_materials_StockMinimum" CHECK ("StockMinimum" >= 0);

COMMENT ON COLUMN "materials"."Status" IS 'Enum: 0-INACTIVE, 1-ACTIVE';
