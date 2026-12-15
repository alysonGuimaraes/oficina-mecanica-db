-- Version 3: vehicle table, linked to its owner (customer).
CREATE TABLE "vehicles" (
    "Id" uuid NOT NULL,
    "CreatedAt" timestamptz NOT NULL,
    "UpdatedAt" timestamptz NULL,
    "Status" integer NOT NULL DEFAULT 1,
    "Brand" varchar(50) NOT NULL,
    "Model" varchar(50) NOT NULL,
    "Plate" varchar(7) NOT NULL,
    "PlateType" integer NOT NULL,
    "Year" integer NOT NULL,
    "VehicleType" integer NOT NULL,
    "CustomerId" uuid NOT NULL,
    CONSTRAINT "PK_vehicles" PRIMARY KEY ("Id")
);

CREATE UNIQUE INDEX "IX_vehicles_Plate" ON "vehicles" ("Plate");
CREATE INDEX "IX_vehicles_CustomerId" ON "vehicles" ("CustomerId");

ALTER TABLE "vehicles" ADD CONSTRAINT "FK_vehicles_customers"
    FOREIGN KEY ("CustomerId") REFERENCES "customers" ("Id");

COMMENT ON COLUMN "vehicles"."Status" IS 'Enum: 0-INACTIVE, 1-ACTIVE';
COMMENT ON COLUMN "vehicles"."PlateType" IS 'Enum: 1-OLD, 2-MERCOSUL';
COMMENT ON COLUMN "vehicles"."VehicleType" IS 'Enum: 1-CAR, 2-MOTORCYCLE, 3-PICKUP, 4-MINIBUS, 5-VAN, 6-OTHER';
