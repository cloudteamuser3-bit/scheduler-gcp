# Module: vm

Provisions a single Compute Engine VM with an attached instance schedule policy
that starts and stops it on a daily recurring schedule.

## What it creates

| Resource | Description |
|---|---|
| `google_compute_resource_policy.instance_schedule` | Daily start/stop schedule in RRULE format |
| `google_compute_instance.scheduler` | e2-micro VM with the schedule attached |

## Cost (dev, me-west1)

e2-micro runs ~12 hours/day due to the schedule.
Approximate monthly cost: **$3–5** (shared-core, partial month of uptime).
10 GB pd-standard boot disk: **~$0.40/mo**.

## Usage
```hcl
# In your root main.tf:

module "vm" {
  source = "../modules/vm"

  project_id             = var.project_id
  region                 = "me-west1"
  zone                   = "me-west1-a"
  vm_name                = "scheduler-vm"
  service_account_email  = module.service_account.email
  startup_script         = file("${path.module}/startup.sh")

  # Schedule — these are the defaults, shown explicitly for clarity
  timezone   = "Asia/Jerusalem"
  start_hour = 10
  stop_hour  = 22
}
```

### variables.tf (in your root)
```hcl
variable "project_id" {
  type = string
}
```

### outputs.tf (in your root)
```hcl
output "vm_name" {
  value = module.vm.instance_name
}
```

### example.tfvars
```hcl
project_id = "my-dev-project-123"
```

## Notes

- The startup script is passed in as a string variable. The pipeline root reads it
  from a file using `file()` or `templatefile()`.
- The VM has **no external IP** by default. Use IAP for SSH access:
```bash
  gcloud compute ssh scheduler-vm --zone=me-west1-a --tunnel-through-iap
```
- If you need an external IP, add `access_config {}` inside the `network_interface` block.
- The `lifecycle { ignore_changes = [metadata] }` block prevents Terraform from
  replacing the VM every time the startup script changes. If you need to force a
  new script, taint the resource manually: `terraform taint module.vm.google_compute_instance.scheduler`