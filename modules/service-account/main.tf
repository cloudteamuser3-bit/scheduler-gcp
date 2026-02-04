################################################################################
# modules/service-account/main.tf
# Service account + IAM bindings
################################################################################

resource "google_service_account" "scheduler" {
  project      = var.project_id
  account_id   = var.account_id
  display_name = var.display_name
}

# ── IAM bindings ────────────────────────────────────────────────────────────
# Each role is a separate resource so you can add/remove roles independently.

resource "google_project_iam_member" "pubsub_publisher" {
  project = var.project_id
  role    = "roles/pubsub.publisher"
  member  = "serviceAccount:${google_service_account.scheduler.email}"
}