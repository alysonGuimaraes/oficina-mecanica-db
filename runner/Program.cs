// Runner do banco: aplica as migrations SQL em ordem e, com --seed, os dados iniciais.
//
// Uso (local):
//   DB_CONNECTION_STRING=... MIGRATIONS_DIR=../migrations dotnet run
//   DB_CONNECTION_STRING=... Settings__Password__AdditionalKey=... SEEDS_DIR=../seeds dotnet run -- --seed [--test-data]
//
// Variáveis de seed:
//   Settings__Password__AdditionalKey   pepper das senhas (o mesmo valor configurado na API)
//   Settings__BootstrapAdmin__Email     admin inicial; só é criado se o e-mail não existir
//   Settings__BootstrapAdmin__Password  senha do admin inicial (mínimo 6 caracteres)
//   Settings__TestData__Password        senha dos dados de teste (só com --test-data; mínimo 6)

using System.Security.Cryptography;
using System.Text;
using DbUp;
using Npgsql;

const int MinimumPasswordLength = 6;
const string TestDataMarkerEmail = "mecanico@autogarage.local";

var connectionString = Required("DB_CONNECTION_STRING");
var migrationsDir = Environment.GetEnvironmentVariable("MIGRATIONS_DIR") ?? "migrations";
var seedsDir = Environment.GetEnvironmentVariable("SEEDS_DIR") ?? "seeds";

EnsureDatabase.For.PostgresqlDatabase(connectionString);

var upgrade = DeployChanges.To
    .PostgresqlDatabase(connectionString)
    .WithScriptsFromFileSystem(migrationsDir)
    .JournalToPostgresqlTable("public", "schema_migrations")
    .WithTransactionPerScript()
    .LogToConsole()
    .Build()
    .PerformUpgrade();

if (!upgrade.Successful)
{
    Console.Error.WriteLine(upgrade.Error);
    return 1;
}

if (args.Contains("--seed"))
{
    var additionalKey = Required("Settings__Password__AdditionalKey");

    await SeedBootstrapAdminAsync(connectionString, seedsDir, additionalKey);

    if (args.Contains("--test-data"))
    {
        await SeedTestDataAsync(connectionString, seedsDir, additionalKey);
    }
}

return 0;

static string Required(string name) =>
    Environment.GetEnvironmentVariable(name) is { Length: > 0 } value
        ? value
        : throw new InvalidOperationException($"{name} is required.");

// Mesmo algoritmo de AutoGarage.Application PasswordEncripter: SHA-512 de "senha" + pepper, em hexadecimal minúsculo.
static string HashPassword(string password, string additionalKey) =>
    Convert.ToHexString(SHA512.HashData(Encoding.UTF8.GetBytes($"{password}{additionalKey}"))).ToLowerInvariant();

static async Task SeedBootstrapAdminAsync(string connectionString, string seedsDir, string additionalKey)
{
    var email = Environment.GetEnvironmentVariable("Settings__BootstrapAdmin__Email");
    var password = Environment.GetEnvironmentVariable("Settings__BootstrapAdmin__Password");

    if (string.IsNullOrWhiteSpace(email) || string.IsNullOrWhiteSpace(password))
    {
        Console.WriteLine("Bootstrap admin: credenciais não configuradas, nada a fazer.");
        return;
    }

    if (password.Length < MinimumPasswordLength)
    {
        throw new ArgumentException($"A senha do admin inicial deve ter pelo menos {MinimumPasswordLength} caracteres.");
    }

    await using var connection = new NpgsqlConnection(connectionString);
    await connection.OpenAsync();

    if (await EmployeeExistsAsync(connection, email))
    {
        Console.WriteLine("Bootstrap admin: já existe, nada a fazer.");
        return;
    }

    await RunSeedAsync(connection, Path.Combine(seedsDir, "bootstrap-admin.sql"), new Dictionary<string, object>
    {
        ["email"] = email,
        ["password_hash"] = HashPassword(password, additionalKey),
    });

    Console.WriteLine("Bootstrap admin: criado.");
}

static async Task SeedTestDataAsync(string connectionString, string seedsDir, string additionalKey)
{
    var password = Environment.GetEnvironmentVariable("Settings__TestData__Password");

    if (string.IsNullOrWhiteSpace(password) || password.Length < MinimumPasswordLength)
    {
        throw new ArgumentException($"A senha dos dados de teste deve ter pelo menos {MinimumPasswordLength} caracteres.");
    }

    await using var connection = new NpgsqlConnection(connectionString);
    await connection.OpenAsync();

    // Idempotente: o mecânico de teste é o marcador de uma execução anterior.
    if (await EmployeeExistsAsync(connection, TestDataMarkerEmail))
    {
        Console.WriteLine("Dados de teste: já existem, nada a fazer.");
        return;
    }

    await RunSeedAsync(connection, Path.Combine(seedsDir, "test-data.sql"), new Dictionary<string, object>
    {
        ["password_hash"] = HashPassword(password, additionalKey),
    });

    Console.WriteLine("Dados de teste: criados.");
}

static async Task<bool> EmployeeExistsAsync(NpgsqlConnection connection, string email)
{
    await using var command = new NpgsqlCommand(
        "SELECT EXISTS (SELECT 1 FROM employees WHERE \"Email\" = @email)", connection);
    command.Parameters.AddWithValue("email", email);

    return (bool)(await command.ExecuteScalarAsync())!;
}

// Cada seed roda em uma única transação: ou entra inteiro, ou não entra.
static async Task RunSeedAsync(NpgsqlConnection connection, string scriptPath, Dictionary<string, object> parameters)
{
    var sql = await File.ReadAllTextAsync(scriptPath);

    await using var transaction = await connection.BeginTransactionAsync();
    await using var command = new NpgsqlCommand(sql, connection, transaction);

    foreach (var (name, value) in parameters)
    {
        command.Parameters.AddWithValue(name, value);
    }

    await command.ExecuteNonQueryAsync();
    await transaction.CommitAsync();
}
