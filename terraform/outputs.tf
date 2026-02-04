################################################################################
# pipeline/outputs.tf
################################################################################

output "vm_name" {
  description = "Name of the scheduler VM."
  value       = module.vm.instance_name
}

output "service_account_email" {
  description = "Email of the scheduler service account."
  value       = module.service_account.email
}

output "pubsub_topic" {
  description = "Full topic ID."
  value       = module.pubsub.topic_id
}

output "pubsub_subscription" {
  description = "Full subscription ID."
  value       = module.pubsub.subscription_id
}

output "pubsub_dlq_topic" {
  description = "Full DLQ topic ID."
  value       = module.pubsub.dlq_topic_id
}