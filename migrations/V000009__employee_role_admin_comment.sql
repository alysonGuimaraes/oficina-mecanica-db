-- Version 9: the ADMIN role (3) has access to every employee route.
COMMENT ON COLUMN "employees"."Role" IS 'Enum: 1-MECHANIC, 2-ATTENDANT, 3-ADMIN';
