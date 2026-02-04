################################################################################
# pipeline/variables.tf
################################################################################

# ── Required — no defaults. Must be set in terraform.tfvars. ────────────────

variable "project_id" {
  description = "GCP project ID."
  type        = string
}

variable "region" {
  description = "GCP region."
  type        = string
}

variable "zone" {
  description = "GCP zone. Must be inside the chosen region."
  type        = string
}

# ── VM ──────────────────────────────────────────────────────────────────────

variable "vm_name" {
  description = "Name of the scheduler VM."
  type        = string
  default     = "scheduler-vm"
}

variable "machine_type" {
  description = "VM machine type."
  type        = string
  default     = "e2-micro"
}

# ── Instance schedule ───────────────────────────────────────────────────────

variable "timezone" {
  description = "IANA timezone for the VM start/stop schedule."
  type        = string
  default     = "Asia/Jerusalem"
}

variable "start_hour" {
  description = "Hour (24h) to start the VM daily."
  type        = number
  default     = 10
}

variable "stop_hour" {
  description = "Hour (24h) to stop the VM daily."
  type        = number
  default     = 22
}

# ── Pub/Sub ─────────────────────────────────────────────────────────────────

variable "topic_name" {
  description = "Pub/Sub topic name."
  type        = string
  default     = "scheduler-ticks"
}

variable "subscription_name" {
  description = "Pub/Sub subscription name."
  type        = string
  default     = "scheduler-ticks-sub"
}

# ── Ticker interval ─────────────────────────────────────────────────────────

variable "tick_interval_seconds" {
  description = "Seconds between ticks. Default 3600 = 1 hour."
  type        = number
  default     = 3600
}