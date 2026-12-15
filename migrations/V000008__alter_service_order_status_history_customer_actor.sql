-- Version 8: status history may have no employee (customer actions), and flags customer actions.
ALTER TABLE "service_order_status_history" ALTER COLUMN "EmployeeId" DROP NOT NULL;

ALTER TABLE "service_order_status_history" ADD COLUMN "IsCustomerAction" boolean NOT NULL DEFAULT false;
