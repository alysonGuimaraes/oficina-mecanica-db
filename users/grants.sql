-- Grants for the database users. Applied after the migrations, on a fresh database.
-- The users themselves are created by the Terraform in terraform/ (before the import).
--
--   autogarage_app       usado pela API: lê e escreve, sem DDL.
--   autogarage_readonly  usado pela função de autenticação (D6): somente leitura.

GRANT USAGE ON SCHEMA public TO autogarage_app, autogarage_readonly;

-- Aplicação: leitura e escrita nas tabelas de negócio.
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO autogarage_app;

-- material_transactions é um livro-razão: a aplicação lê e insere, nunca altera ou apaga.
REVOKE UPDATE, DELETE ON "material_transactions" FROM autogarage_app;

-- Função de autenticação: somente leitura, e somente na tabela que ela consulta (customers).
GRANT SELECT ON "customers" TO autogarage_readonly;
