################################################################################
# pipeline/main.tf
# Root module. Wires all child modules together.
################################################################################

# ── Service account ─────────────────────────────────────────────────────────
module "service_account" {
  source = "../modules/service-account"

  project_id = var.project_id
}

# ── Pub/Sub ─────────────────────────────────────────────────────────────────
module "pubsub" {
  source = "../modules/pubsub"

  project_id        = var.project_id
  topic_name        = var.topic_name
  subscription_name = var.subscription_name
}

# ── VM ──────────────────────────────────────────────────────────────────────
# The startup script is templated here so it can inject the topic path and
# tick interval at apply time. No hardcoded values on the VM.
module "vm" {
  source = "../modules/vm"

  project_id            = var.project_id
  region                = var.region
  zone                  = var.zone
  vm_name               = var.vm_name
  machine_type          = var.machine_type
  service_account_email = module.service_account.email

  # Schedule
  timezone   = var.timezone
  start_hour = var.start_hour
  stop_hour  = var.stop_hour

  # The startup script. Templated with the topic and interval.
  startup_script = templatefile("${path.module}/startup.sh.tpl", {
    topic_path    = "projects/${var.project_id}/topics/${var.topic_name}"
    project_id    = var.project_id
    tick_interval = var.tick_interval_seconds
  })

  # Depends on the SA existing before the VM tries to use it
  depends_on = [module.service_account]
}