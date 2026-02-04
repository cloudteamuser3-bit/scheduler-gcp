################################################################################
# modules/service-account/outputs.tf
################################################################################

output "email" {
  description = "Email address of the service account."
  value       = google_service_account.scheduler.email
}

output "name" {
  description = "Full resource name of the service account."
  value       = google_service_account.scheduler.name
}