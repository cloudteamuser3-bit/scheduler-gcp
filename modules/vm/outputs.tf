################################################################################
# modules/vm/outputs.tf
################################################################################

output "instance_name" {
  description = "Name of the created VM instance."
  value       = google_compute_instance.scheduler.name
}

output "instance_self_link" {
  description = "Self link of the VM instance."
  value       = google_compute_instance.scheduler.self_link
}

output "schedule_policy_self_link" {
  description = "Self link of the instance schedule resource policy."
  value       = google_compute_resource_policy.instance_schedule.self_link
}