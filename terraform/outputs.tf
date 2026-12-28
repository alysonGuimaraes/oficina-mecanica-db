output "database_name" {
  description = "Name of the application database"
  value       = var.database_name
}

output "database_instance_name" {
  description = "Name of the Cloud SQL instance"
  value       = data.google_sql_database_instance.main.name
}

output "database_private_ip" {
  description = "Private IP of the Cloud SQL instance, read from the infra state"
  value       = data.terraform_remote_state.infra.outputs.database_private_ip
}

output "import_bucket" {
  description = "Bucket used to stage the import file"
  value       = google_storage_bucket.import.name
}

output "app_user" {
  description = "Application database user (password in Secret Manager: autogarage-db-app-password)"
  value       = google_sql_user.app.name
}

output "customer_auth_user" {
  description = "Customer authentication user, reads only the customers table (password in Secret Manager: autogarage-db-customer-auth-password)"
  value       = google_sql_user.customer_auth.name
}

output "employee_auth_user" {
  description = "Employee authentication user, reads only the employees table (password in Secret Manager: autogarage-db-employee-auth-password)"
  value       = google_sql_user.employee_auth.name
}

output "notifier_user" {
  description = "Notification user, reads and marks the outbox table (password in Secret Manager: autogarage-db-notifier-password)"
  value       = google_sql_user.notifier.name
}
