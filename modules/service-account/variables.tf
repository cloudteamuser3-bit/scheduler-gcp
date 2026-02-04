################################################################################
# modules/service-account/variables.tf
################################################################################

variable "project_id" {
  description = "GCP project ID."
  type        = string
}

variable "account_id" {
  description = "The account_id (becomes the unique part of the email)."
  type        = string
  default     = "scheduler-sa"
}

variable "display_name" {
  description = "Human-readable name in the console."
  type        = string
  default     = "Scheduler Service Account"
}