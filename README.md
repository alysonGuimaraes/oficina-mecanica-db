# oficina-mecanica-db

Banco de dados do projeto Oficina Mecânica (PostgreSQL 15): migrations em SQL, dados iniciais, usuários do banco e o workflow que os aplica no Cloud SQL.

Este repositório não tem código de aplicação. A API (`oficina-mecanica-api`) usa o schema criado aqui, e a instância do Cloud SQL é criada pelo `oficina-mecanica-infra`.

## Estrutura

```
migrations/   scripts V000001 a V000008, na ordem de versão
seeds/        administrador inicial (bootstrap-admin.sql)
users/        permissões do usuário da aplicação e do somente leitura
terraform/    banco, usuários, senhas no Secret Manager e bucket de importação
scripts/      build-import.sh, que monta o arquivo SQL de importação
local/        dados de teste para o ambiente local (não aplicados no cluster)
```

Cada script corresponde a uma versão das migrations FluentMigrator que existiam na API. O schema resultante foi comparado com o da API (`pg_dump -s`) e é idêntico, exceto pelos comentários `COMMENT ON COLUMN`, que documentam os valores dos enums e só existem aqui.

## Workflow `Database`

Disparo manual, em **Actions → Database → Run workflow**, com a ação `apply` ou `destroy`.

- **`apply`:** deve rodar depois do `apply` do `oficina-mecanica-infra` e antes do deploy da API.
- **`destroy`:** deve rodar **antes** do `destroy` do `oficina-mecanica-infra`. O banco e os usuários existem dentro da instância do Cloud SQL, que a infra remove. O job confirma que o state ficou vazio.

1. **Database and users:** `terraform apply` em `terraform/`. Cria o banco `autogarage`, os usuários `autogarage_app` e `autogarage_readonly`, as senhas no Secret Manager (`autogarage-db-app-password` e `autogarage-db-readonly-password`) e o bucket de importação.
2. **Import schema:** monta um único arquivo com `BEGIN`, as migrations em ordem, os grants e, se `bootstrap_admin` estiver marcado, o administrador inicial. Envia o arquivo ao bucket, roda `gcloud sql import sql` e remove o arquivo do bucket.

O arquivo é aplicado em um banco novo. Não há tabela de controle de versão, então rodar de novo no mesmo banco falha, o que é seguro. Para ambientes de estudo, que são criados e destruídos, isso não é problema.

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

## Pendências

- Permissões da conta de serviço do pipeline para Cloud SQL, Secret Manager e Storage, a serem confirmadas na primeira execução.
- Grants da tabela `outbox` para o usuário da função, na fase 4.
- Dados de teste locais: o `docker compose` vai aplicar `local/test-data.sql` depois que o placeholder de senha for preenchido.

Documentação do modelo de dados: [docs/arquitetura/modelo-de-dados.md](https://github.com/alysonGuimaraes/oficina-mecanica-api/blob/main/docs/arquitetura/modelo-de-dados.md), no repositório da API.

## Licença

MIT. Veja [LICENSE](LICENSE).
