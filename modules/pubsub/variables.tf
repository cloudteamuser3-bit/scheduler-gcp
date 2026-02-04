################################################################################
# modules/pubsub/variables.tf
################################################################################

variable "project_id" {
  description = "GCP project ID."
  type        = string
}

variable "topic_name" {
  description = "Name of the Pub/Sub topic."
  type        = string
  default     = "scheduler-ticks"
}

variable "subscription_name" {
  description = "Name of the pull subscription."
  type        = string
  default     = "scheduler-ticks-sub"
}

variable "ack_deadline_seconds" {
  description = "Seconds before an unacknowledged message is redelivered."
  type        = number
  default     = 10
}

variable "max_delivery_attempts" {
  description = "Number of delivery attempts before a message is sent to the DLQ."
  type        = number
  default     = 5
}

variable "retention_duration" {
  description = "How long messages are retained. RFC 3339 duration string."
  type        = string
  default     = "604800s" # 7 days
}