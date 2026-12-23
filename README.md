# oficina-mecanica-db

Banco de dados do projeto Oficina Mecânica (PostgreSQL 15): migrations em SQL, dados iniciais, usuários do banco e o workflow que os aplica no Cloud SQL.

Este repositório não tem código de aplicação. A API (`oficina-mecanica-api`) usa o schema criado aqui, e a instância do Cloud SQL é criada pelo `oficina-mecanica-infra`.

As migrations e o seed do administrador são aplicados pelo workflow `Database`, no Cloud SQL. Os dados de teste e a imagem local são usados só pelo ambiente de testes da API.

## Estrutura

```
migrations/   scripts V000001 a V000008, na ordem de versão
seeds/        administrador inicial (bootstrap-admin.sql), aplicado no cluster
users/        permissões do usuário da aplicação e do somente leitura
terraform/    banco, usuários, senhas no Secret Manager e bucket de importação
scripts/      build-import.sh, que monta o arquivo SQL de importação do cluster
local/        dados de teste e o script de seed local. Nunca aplicados no cluster
Dockerfile    imagem PostgreSQL local com schema e dados de teste, usada pelo docker compose da API
```

Cada script corresponde a uma versão das migrations FluentMigrator que existiam na API. O schema resultante foi comparado com o da API (`pg_dump -s`) e é idêntico, exceto pelos comentários `COMMENT ON COLUMN`, que documentam os valores dos enums e só existem aqui.

## Workflow `Database`

Disparo manual, em **Actions → Database → Run workflow**, com a ação `apply` ou `destroy`.

- **`apply`:** deve rodar depois do `apply` do `oficina-mecanica-infra` e antes do deploy da API.
- **`destroy`:** deve rodar **antes** do `destroy` do `oficina-mecanica-infra`. O banco e os usuários existem dentro da instância do Cloud SQL, que a infra remove. O job confirma que o state ficou vazio.

1. **Database and users:** `terraform apply` em `terraform/`. Cria o banco `autogarage`, os usuários `autogarage_app`, `autogarage_customer_auth` e `autogarage_employee_auth`, as senhas no Secret Manager (`autogarage-db-app-password`, `autogarage-db-customer-auth-password` e `autogarage-db-employee-auth-password`) e o bucket de importação.
2. **Import schema:** monta um único arquivo com `BEGIN`, as migrations em ordem, os grants e, se `bootstrap_admin` estiver marcado, o administrador inicial. Envia o arquivo ao bucket, roda `gcloud sql import sql` e remove o arquivo do bucket.

O arquivo é aplicado em um banco novo. Não há tabela de controle de versão, então rodar de novo no mesmo banco falha, o que é seguro. Para ambientes de estudo, que são criados e destruídos, isso não é problema.

## Ambiente local

O `Dockerfile` monta uma imagem `postgres:15` com o schema e os dados de teste. O docker compose da API a constrói diretamente deste repositório, sem precisar de uma cópia local.

- **Ordem de inicialização:** as migrations (`V*.sql`) rodam primeiro, e depois o `zz-local-seed.sh`. O prefixo `zz-` garante essa ordem.
- **Dados de teste:** `local/test-data.sql` (funcionários, clientes, veículos, serviços, materiais e ordens de serviço) e o administrador de `seeds/bootstrap-admin.sql`. Os hashes das senhas são gerados na inicialização com o pepper de teste, que deve ser o mesmo da API no compose.
- **Idempotência:** o seed só roda em um banco sem funcionários. Para recriar os dados, derrube o ambiente com `docker compose down`.

A imagem local contém dados de teste com senhas conhecidas. **Não publique essa imagem em nenhum registry usado pelo cluster.** O workflow `Database` não usa o Dockerfile nem a pasta `local/`: o import de produção lê apenas `migrations/`, `users/` e `seeds/bootstrap-admin.sql`.

## Secrets do repositório

| Nome | Tipo | Uso |
|---|---|---|
| `GCP_PROJECT_ID` | Secret | Projeto GCP |
| `GCP_WORKLOAD_IDENTITY_PROVIDER` | Secret | Autenticação WIF |
| `GCP_SERVICE_ACCOUNT` | Secret | Conta de serviço do pipeline |
| `GCP_REGION` | Variable | Região (`southamerica-east1`) |
| `PASSWORD_ADDITIONAL_KEY` | Secret | Pepper das senhas. Deve ser igual ao configurado na API |
| `BOOTSTRAP_ADMIN_EMAIL` | Secret | E-mail do administrador inicial |
| `BOOTSTRAP_ADMIN_PASSWORD` | Secret | Senha do administrador inicial (mínimo 6 caracteres) |

As senhas dos usuários do banco não são secrets do GitHub: o Terraform as gera e grava no Secret Manager.

## Convenções

- Tabelas e colunas usam PascalCase entre aspas, como o EF Core gera na API.
- Tabelas de entidade têm `Id` (uuid), `CreatedAt`, `UpdatedAt` e `Status`. A exceção é `material_transactions`, que é imutável e não pode sofrer `UPDATE` nem `DELETE` pela aplicação.
- Enums são gravados como inteiros. A correspondência está nos comentários das colunas.
- Nomes de constraints seguem `PK_`, `FK_`, `IX_` e `CK_`, como nas migrations originais.

Documentação do modelo de dados: [docs/arquitetura/modelo-de-dados.md](https://github.com/alysonGuimaraes/oficina-mecanica-api/blob/main/docs/arquitetura/modelo-de-dados.md), no repositório da API.

## Licença

MIT. Veja [LICENSE](LICENSE).
