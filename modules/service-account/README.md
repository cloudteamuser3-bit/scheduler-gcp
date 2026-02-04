# Module: service-account

Creates an IAM service account and binds it with the minimum roles needed
for the scheduler to function. Currently that's just `roles/pubsub.publisher`.

## What it creates

| Resource | Description |
|---|---|
| `google_service_account.scheduler` | The SA itself |
| `google_project_iam_member.pubsub_publisher` | Grants `roles/pubsub.publisher` |

## Cost

Service accounts and IAM bindings are **free**.

## Adding more roles

If your scheduler needs to do more (e.g. write to GCS, read from Cloud SQL),
add another `google_project_iam_member` block in `main.tf`:
```hcl
resource "google_project_iam_member" "storage_writer" {
  project = var.project_id
  role    = "roles/storage.objectCreator"
  member  = "serviceAccount:${google_service_account.scheduler.email}"
}
```

## Usage
```hcl
module "service_account" {
  source = "../modules/service-account"

  project_id   = var.project_id
  account_id   = "scheduler-sa"
}
```

### variables.tf
```hcl
variable "project_id" {
  type = string
}
```

### outputs.tf
```hcl
output "sa_email" {
  value = module.service_account.email
}
```

### example.tfvars
```hcl
project_id = "my-dev-project-123"
```

## Notes

- The SA email is an output. The VM module takes it as an input.
  The pipeline root wires them together.
- Never give this SA more roles than it needs. `roles/pubsub.publisher` is the
  only one required for the ticker.