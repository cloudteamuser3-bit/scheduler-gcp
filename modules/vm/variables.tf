################################################################################
# modules/vm/variables.tf
################################################################################

variable "project_id" {
  description = "GCP project ID."
  type        = string
}

variable "region" {
  description = "GCP region (e.g. me-west1)."
  type        = string
}

variable "zone" {
  description = "GCP zone (e.g. me-west1-a)."
  type        = string
}

variable "vm_name" {
  description = "Name of the VM instance."
  type        = string
  default     = "scheduler-vm"
}

variable "machine_type" {
  description = "Compute machine type. e2-micro for dev."
  type        = string
  default     = "e2-micro"
}

variable "boot_image" {
  description = "Boot disk image. Debian 12 is lightweight and well-supported."
  type        = string
  default     = "debian-cloud/debian-12"
}

variable "disk_size_gb" {
  description = "Boot disk size in GB."
  type        = number
  default     = 10
}

variable "disk_type" {
  description = "Boot disk type. pd-standard is cheapest."
  type        = string
  default     = "pd-standard"
}

variable "network" {
  description = "VPC network name or self_link."
  type        = string
  default     = "default"
}

variable "subnetwork" {
  description = "Subnetwork name or self_link. Empty string = default subnet in the region."
  type        = string
  default     = ""
}

variable "service_account_email" {
  description = "Email of the service account to attach to the VM."
  type        = string
}

variable "startup_script" {
  description = "Shell script to run on boot. Passed in from the pipeline root."
  type        = string
}

# ── Instance schedule variables ─────────────────────────────────────────────

variable "timezone" {
  description = "IANA timezone for the instance schedule."
  type        = string
  default     = "Asia/Jerusalem"
}

variable "start_hour" {
  description = "Hour (24h) to start the VM each day."
  type        = number
  default     = 10
}

variable "stop_hour" {
  description = "Hour (24h) to stop the VM each day."
  type        = number
  default     = 22
}