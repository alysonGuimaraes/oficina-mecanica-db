-- Admin inicial. O runner só executa este script quando o e-mail ainda não existe.
-- Parâmetros: @email, @password_hash.
INSERT INTO employees ("Id", "CreatedAt", "UpdatedAt", "Status", "Name", "Email", "PasswordHash", "Role")
VALUES (gen_random_uuid(), now(), NULL, 1, 'Admin', @email, @password_hash, 2);
