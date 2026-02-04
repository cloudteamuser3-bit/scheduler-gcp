################################################################################
# modules/vm/main.tf
# Compute Engine e2-micro + instance schedule (start/stop daily)
################################################################################

# ── Instance schedule policy ────────────────────────────────────────────────
resource "google_compute_resource_policy" "instance_schedule" {
  project = var.project_id
  region  = var.region
  name    = "${var.vm_name}-schedule"

  instance_schedule_policy {
    vm_start_schedule {
      schedule = "0 ${var.start_hour} * * *"
    }
    vm_stop_schedule {
      schedule = "0 ${var.stop_hour} * * *"
    }
    time_zone = var.timezone
  }
}

# ── VM instance ─────────────────────────────────────────────────────────────
resource "google_compute_instance" "scheduler" {
  project      = var.project_id
  zone         = var.zone
  name         = var.vm_name
  machine_type = var.machine_type

  resource_policies = [google_compute_resource_policy.instance_schedule.self_link]

  # Startup script installs the ticker and registers it as a systemd service.
  # Idempotent — safe to re-run on every boot.
  metadata = {
    startup-script = var.startup_script
  }

  boot_disk {
    initialize_params {
      image = var.boot_image
      size  = var.disk_size_gb
      type  = var.disk_type
    }
    auto_delete = true
  }

  network_interface {
    network    = var.network
    subnetwork = var.subnetwork

    # No external IP — use IAP for SSH access
    # If you need external IP, add: access_config {}
  }

  service_account {
    email  = var.service_account_email
    scopes = ["https://www.googleapis.com/auth/pubsub"]
  }

  # Prevents instance replacement when startup-script changes
  lifecycle {
    ignore_changes = [metadata]
  }
}