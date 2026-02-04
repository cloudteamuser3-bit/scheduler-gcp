################################################################################
# modules/pubsub/outputs.tf
################################################################################

output "topic_id" {
  description = "Full resource ID of the main topic."
  value       = google_pubsub_topic.main.id
}

output "topic_name" {
  description = "Short name of the main topic."
  value       = google_pubsub_topic.main.name
}

output "subscription_id" {
  description = "Full resource ID of the pull subscription."
  value       = google_pubsub_subscription.main.id
}

output "dlq_topic_id" {
  description = "Full resource ID of the dead letter topic."
  value       = google_pubsub_topic.dlq.id
}

output "dlq_topic_name" {
  description = "Short name of the dead letter topic."
  value       = google_pubsub_topic.dlq.name
}