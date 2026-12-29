# ==========================================
# 1. INFRA DEPENDENCY (state of oficina-mecanica-infra)
# ==========================================
data "terraform_remote_state" "infra" {
  backend = "gcs"

  config = {
    bucket = "autogarage-tfstate-production"
    prefix = "terraform/infra"
  }
}

# The Cloud SQL instance is created by the infra stack. This stack only reads it.
data "google_sql_database_instance" "main" {
  name = var.instance_name
}

# ==========================================
# 2. DATABASE AND USERS
# ==========================================
# The API no longer creates the database on startup, so this stack creates it.
resource "google_sql_database" "app" {
  name     = var.database_name
  instance = data.google_sql_database_instance.main.name
}

# Passwords are generated here and stored only in Secret Manager. The API
# receives its password through the release pipeline; the read-only user is read
# only by the authentication function (D6).
resource "random_password" "app" {
  length  = 32
  special = false
}

resource "random_password" "customer_auth" {
  length  = 32
  special = false
}

resource "random_password" "employee_auth" {
  length  = 32
  special = false
}

resource "google_sql_user" "app" {
  name     = "autogarage_app"
  instance = data.google_sql_database_instance.main.name
  password = random_password.app.result
}

resource "google_sql_user" "customer_auth" {
  name     = "autogarage_customer_auth"
  instance = data.google_sql_database_instance.main.name
  password = random_password.customer_auth.result
}

resource "google_sql_user" "employee_auth" {
  name     = "autogarage_employee_auth"
  instance = data.google_sql_database_instance.main.name
  password = random_password.employee_auth.result
}

# ==========================================
# 3. SECRET MANAGER (database credentials only)
# ==========================================
resource "google_secret_manager_secret" "app_password" {
  secret_id = "autogarage-db-app-password"

  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_version" "app_password" {
  secret      = google_secret_manager_secret.app_password.id
  secret_data = random_password.app.result
}

resource "google_secret_manager_secret" "customer_auth_password" {
  secret_id = "autogarage-db-customer-auth-password"

  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_version" "customer_auth_password" {
  secret      = google_secret_manager_secret.customer_auth_password.id
  secret_data = random_password.customer_auth.result
}

resource "google_secret_manager_secret" "employee_auth_password" {
  secret_id = "autogarage-db-employee-auth-password"

  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_version" "employee_auth_password" {
  secret      = google_secret_manager_secret.employee_auth_password.id
  secret_data = random_password.employee_auth.result
}

# ==========================================
# 4. IMPORT BUCKET (temporary SQL files for gcloud sql import)
# ==========================================
resource "google_storage_bucket" "import" {
  name                        = "${var.project_id}-db-import"
  location                    = var.region
  uniform_bucket_level_access = true
  force_destroy               = true

  # Import files are removed by the workflow; this rule is a safety net.
  lifecycle_rule {
    condition {
      age = 1
    }
    action {
      type = "Delete"
    }
  }
}

# Cloud SQL reads the file from the bucket during the import.
resource "google_storage_bucket_iam_member" "import_instance_reader" {
  bucket = google_storage_bucket.import.name
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${data.google_sql_database_instance.main.service_account_email_address}"
}

# ==========================================
# AUTHENTICATION FUNCTIONS: DATABASE PASSWORD ACCESS
# ==========================================
# Each function reads only its own database user's password. The service accounts are created by
# oficina-mecanica-infra, which runs before this stack.
resource "google_secret_manager_secret_iam_member" "customer_function_db_password" {
  secret_id = google_secret_manager_secret.customer_auth_password.id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:auth-customer@${var.project_id}.iam.gserviceaccount.com"
}

resource "google_secret_manager_secret_iam_member" "employee_function_db_password" {
  secret_id = google_secret_manager_secret.employee_auth_password.id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:auth-employee@${var.project_id}.iam.gserviceaccount.com"
}

resource "random_password" "notifier" {
  length  = 32
  special = false
}

resource "google_sql_user" "notifier" {
  name     = "autogarage_notifier"
  instance = data.google_sql_database_instance.main.name
  password = random_password.notifier.result
}

resource "google_secret_manager_secret" "notifier_password" {
  secret_id = "autogarage-db-notifier-password"

  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_version" "notifier_password" {
  secret      = google_secret_manager_secret.notifier_password.id
  secret_data = random_password.notifier.result
}
