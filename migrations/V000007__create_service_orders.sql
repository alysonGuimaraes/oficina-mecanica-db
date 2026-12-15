-- Version 7: service orders, their service and material lines, and status history.
CREATE TABLE "service_orders" (
    "Id" uuid NOT NULL,
    "CustomerId" uuid NOT NULL,
    "VehicleId" uuid NOT NULL,
    "Status" integer NOT NULL,
    "BudgetTotal" numeric(10,2) NULL,
    "BudgetSentAt" timestamptz NULL,
    "Observation" varchar(500) NULL,
    "CancellationReason" varchar(500) NULL,
    "CreatedAt" timestamptz NOT NULL,
    "UpdatedAt" timestamptz NULL,
    CONSTRAINT "PK_service_orders" PRIMARY KEY ("Id")
);

ALTER TABLE "service_orders" ADD CONSTRAINT "FK_service_orders_customers"
    FOREIGN KEY ("CustomerId") REFERENCES "customers" ("Id");
ALTER TABLE "service_orders" ADD CONSTRAINT "FK_service_orders_vehicles"
    FOREIGN KEY ("VehicleId") REFERENCES "vehicles" ("Id");

CREATE INDEX "IX_service_orders_CustomerId" ON "service_orders" ("CustomerId");
CREATE INDEX "IX_service_orders_VehicleId" ON "service_orders" ("VehicleId");
CREATE INDEX "IX_service_orders_Status" ON "service_orders" ("Status");

ALTER TABLE "service_orders" ADD CONSTRAINT "CK_service_orders_BudgetTotal" CHECK ("BudgetTotal" >= 0);

COMMENT ON COLUMN "service_orders"."Status" IS 'Enum: 1-RECEIVED, 2-IN_DIAGNOSIS, 3-AWAITING_APPROVAL, 4-AWAITING_MATERIALS, 5-IN_EXECUTION, 6-FINISHED, 7-CANCELLED, 8-DELIVERED';

CREATE TABLE "service_order_services" (
    "Id" uuid NOT NULL,
    "CreatedAt" timestamptz NOT NULL,
    "UpdatedAt" timestamptz NULL,
    "Status" integer NOT NULL DEFAULT 1,
    "ServiceOrderId" uuid NOT NULL,
    "ServiceId" uuid NOT NULL,
    "Price" numeric(10,2) NOT NULL,
    CONSTRAINT "PK_service_order_services" PRIMARY KEY ("Id")
);

ALTER TABLE "service_order_services" ADD CONSTRAINT "FK_service_order_services_service_orders"
    FOREIGN KEY ("ServiceOrderId") REFERENCES "service_orders" ("Id");
ALTER TABLE "service_order_services" ADD CONSTRAINT "FK_service_order_services_services"
    FOREIGN KEY ("ServiceId") REFERENCES "services" ("Id");

CREATE INDEX "IX_service_order_services_ServiceOrderId" ON "service_order_services" ("ServiceOrderId");
CREATE UNIQUE INDEX "IX_service_order_services_ServiceOrderId_ServiceId"
    ON "service_order_services" ("ServiceOrderId", "ServiceId");

ALTER TABLE "service_order_services" ADD CONSTRAINT "CK_service_order_services_Price" CHECK ("Price" > 0);

COMMENT ON COLUMN "service_order_services"."Status" IS 'Enum: 0-INACTIVE, 1-ACTIVE';

CREATE TABLE "service_order_materials" (
    "Id" uuid NOT NULL,
    "CreatedAt" timestamptz NOT NULL,
    "UpdatedAt" timestamptz NULL,
    "Status" integer NOT NULL DEFAULT 1,
    "ServiceOrderId" uuid NOT NULL,
    "MaterialId" uuid NOT NULL,
    "Quantity" integer NOT NULL,
    "UnitPrice" numeric(10,2) NOT NULL,
    CONSTRAINT "PK_service_order_materials" PRIMARY KEY ("Id")
);

ALTER TABLE "service_order_materials" ADD CONSTRAINT "FK_service_order_materials_service_orders"
    FOREIGN KEY ("ServiceOrderId") REFERENCES "service_orders" ("Id");
ALTER TABLE "service_order_materials" ADD CONSTRAINT "FK_service_order_materials_materials"
    FOREIGN KEY ("MaterialId") REFERENCES "materials" ("Id");

CREATE INDEX "IX_service_order_materials_ServiceOrderId" ON "service_order_materials" ("ServiceOrderId");
CREATE UNIQUE INDEX "IX_service_order_materials_ServiceOrderId_MaterialId"
    ON "service_order_materials" ("ServiceOrderId", "MaterialId");

ALTER TABLE "service_order_materials" ADD CONSTRAINT "CK_service_order_materials_Quantity" CHECK ("Quantity" > 0);
ALTER TABLE "service_order_materials" ADD CONSTRAINT "CK_service_order_materials_UnitPrice" CHECK ("UnitPrice" >= 0);

COMMENT ON COLUMN "service_order_materials"."Status" IS 'Enum: 0-INACTIVE, 1-ACTIVE';

CREATE TABLE "service_order_status_history" (
    "Id" uuid NOT NULL,
    "ServiceOrderId" uuid NOT NULL,
    "EventType" integer NOT NULL,
    "FromStatus" integer NULL,
    "ToStatus" integer NULL,
    "ItemId" uuid NULL,
    "ItemDirection" integer NULL,
    "EmployeeId" uuid NOT NULL,
    "CreatedAt" timestamptz NOT NULL,
    CONSTRAINT "PK_service_order_status_history" PRIMARY KEY ("Id")
);

ALTER TABLE "service_order_status_history" ADD CONSTRAINT "FK_service_order_status_history_service_orders"
    FOREIGN KEY ("ServiceOrderId") REFERENCES "service_orders" ("Id");
ALTER TABLE "service_order_status_history" ADD CONSTRAINT "FK_service_order_status_history_employees"
    FOREIGN KEY ("EmployeeId") REFERENCES "employees" ("Id");

CREATE INDEX "IX_service_order_status_history_ServiceOrderId" ON "service_order_status_history" ("ServiceOrderId");

ALTER TABLE "service_order_status_history" ADD CONSTRAINT "CK_service_order_status_history_Item"
    CHECK (("ItemId" IS NULL) = ("ItemDirection" IS NULL));

COMMENT ON COLUMN "service_order_status_history"."EventType" IS 'Enum: 1-STATUS_CHANGE, 2-ITEM_SERVICE, 3-ITEM_MATERIAL';
COMMENT ON COLUMN "service_order_status_history"."ItemDirection" IS 'Enum: 1-IN, 2-OUT';

ALTER TABLE "material_transactions" ADD COLUMN "ServiceOrderId" uuid NULL;

ALTER TABLE "material_transactions" ADD CONSTRAINT "FK_material_transactions_service_orders"
    FOREIGN KEY ("ServiceOrderId") REFERENCES "service_orders" ("Id");

CREATE INDEX "IX_material_transactions_ServiceOrderId" ON "material_transactions" ("ServiceOrderId");
