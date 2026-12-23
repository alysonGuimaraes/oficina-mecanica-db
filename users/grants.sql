-- Grants for the database users. Applied after the migrations, on a fresh database.
-- The users themselves are created by the Terraform in terraform/ (before the import).
--
--   autogarage_app            usado pela API: lê e escreve, sem DDL.
--   autogarage_customer_auth  usado pela função de autenticação de cliente: somente leitura em customers.
--   autogarage_employee_auth  usado pela função de autenticação de funcionário: somente leitura em employees.

GRANT USAGE ON SCHEMA public TO autogarage_app, autogarage_customer_auth, autogarage_employee_auth;

-- Aplicação: leitura e escrita nas tabelas de negócio.
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO autogarage_app;

-- material_transactions é um livro-razão: a aplicação lê e insere, nunca altera ou apaga.
REVOKE UPDATE, DELETE ON "material_transactions" FROM autogarage_app;

-- Função de autenticação: somente leitura, e somente na tabela que ela consulta (customers).
GRANT SELECT ON "customers" TO autogarage_customer_auth;

-- Função de autenticação de funcionário: somente leitura, e somente na tabela que ela consulta (employees).
GRANT SELECT ON "employees" TO autogarage_employee_auth;
