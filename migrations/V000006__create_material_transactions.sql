-- Version 6: stock movements. Immutable: no Status and no UpdatedAt.
CREATE TABLE "material_transactions" (
    "Id" uuid NOT NULL,
    "MaterialId" uuid NOT NULL,
    "Type" integer NOT NULL,
    "Quantity" integer NOT NULL,
    "BalanceAfter" integer NOT NULL,
    "CreatedAt" timestamptz NOT NULL,
    CONSTRAINT "PK_material_transactions" PRIMARY KEY ("Id")
);

CREATE INDEX "IX_material_transactions_MaterialId" ON "material_transactions" ("MaterialId");

ALTER TABLE "material_transactions" ADD CONSTRAINT "FK_material_transactions_materials"
    FOREIGN KEY ("MaterialId") REFERENCES "materials" ("Id");

ALTER TABLE "material_transactions" ADD CONSTRAINT "CK_material_transactions_Quantity" CHECK ("Quantity" > 0);
ALTER TABLE "material_transactions" ADD CONSTRAINT "CK_material_transactions_BalanceAfter" CHECK ("BalanceAfter" >= 0);

COMMENT ON COLUMN "material_transactions"."Type" IS 'Enum: 1-IN, 2-OUT';
