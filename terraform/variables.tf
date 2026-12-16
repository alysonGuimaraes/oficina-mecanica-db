variable "project_id" {
  description = "The Google Cloud Project ID"
  type        = string
}

variable "region" {
  description = "The Google Cloud region (must match the infra stack)"
  type        = string
  default     = "southamerica-east1"
}

variable "instance_name" {
  description = "Name of the Cloud SQL instance created by the infra stack"
  type        = string
  default     = "autogarage-db-instance"
}

variable "database_name" {
  description = "Name of the application database"
  type        = string
  default     = "autogarage"
}
