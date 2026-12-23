-- Bootstrap admin. Applied by scripts/build-import.sh on a fresh database only.
-- Placeholders are replaced at build time:
--   __BOOTSTRAP_ADMIN_EMAIL__          e-mail of the first administrator
--   __BOOTSTRAP_ADMIN_PASSWORD_HASH__  SHA-512 of (password + PASSWORD_ADDITIONAL_KEY), lowercase hex
INSERT INTO employees ("Id", "CreatedAt", "UpdatedAt", "Status", "Name", "Email", "PasswordHash", "Role")
VALUES (gen_random_uuid(), now(), NULL, 1, 'Admin', '__BOOTSTRAP_ADMIN_EMAIL__', '__BOOTSTRAP_ADMIN_PASSWORD_HASH__', 3);
