################################################################################
# modules/pubsub/main.tf
# Pub/Sub topic + pull subscription
################################################################################

resource "google_pubsub_topic" "main" {
  project = var.project_id
  name    = var.topic_name

  # Messages older than this are automatically deleted from the topic.
  # 7 days is the GCP default and a safe value for dev.
  message_retention_duration = var.retention_duration
}

resource "google_pubsub_subscription" "main" {
  project = var.project_id
  name    = var.subscription_name
  topic   = google_pubsub_topic.main.id

  # How long a message stays undelivered before it's redelivered.
  # 10 seconds is fine for dev — keeps retries fast.
  ack_deadline_seconds = var.ack_deadline_seconds

  # Dead letter config: after max_delivery_attempts, message goes to the DLQ topic.
  dead_letter_policy {
    dead_letter_topic     = google_pubsub_topic.dlq.id
    max_delivery_attempts = var.max_delivery_attempts
  }

  # Retention: how long an unacknowledged message is kept in the subscription.
  message_retention_duration = var.retention_duration
}

################################################################################
# Dead letter topic — one per subscription, catches permanently failed messages
################################################################################

resource "google_pubsub_topic" "dlq" {
  project = var.project_id
  name    = "${var.topic_name}-dlq"

  message_retention_duration = var.retention_duration
}