################################################################################
# pipeline/backend.tf
# GCS backend. Values are injected via backend.tfvars at init time.
#
# terraform init -backend-config=backend.tfvars
################################################################################

terraform {
  backend "gcs" {}
}