# pipeline

This is the root Terraform configuration. It wires all the modules together
and deploys the full scheduler stack into a single GCP project.

---

## What this deploys
```
pipeline/
├── provider.tf          — Google provider config + version constraints
├── backend.tf           — GCS remote state backend
├── backend.tfvars       — Bucket + prefix for the backend (init-time only)
├── variables.tf         — All input variables
├── main.tf              — Module calls + startup script template
├── outputs.tf           — What Terraform prints after apply
├── terraform.tfvars     — Your values for the variables
├── startup.sh.tpl       — Templated shell script that runs on VM boot
└── README.md            — This file
```

### Resources created

| Module | What it creates | Approx. monthly cost |
|---|---|---|
| `service_account` | IAM SA + pubsub.publisher binding | Free |
| `pubsub` | Topic + subscription + DLQ topic | <$1 |
| `vm` | e2-micro VM + instance schedule policy | $3–5 (runs ~12h/day) |
| | **Total** | **~$5–7/mo** |

Costs assume me-west1, e2-micro, 10 GB pd-standard, and ~24 Pub/Sub messages/day.

---

## Prerequisites

1. **GCP project** with billing enabled.
2. **APIs enabled** in your project:
   - Compute Engine API
   - Pub/Sub API
   - IAM API
```bash
   gcloud services enable compute.googleapis.com pubsub.googleapis.com iam.googleapis.com
```
3. **Terraform** >= 1.5.0 installed locally.
4. **GCS bucket** for remote state (create once, reuse across projects):
```bash
   gcloud storage buckets create gs://my-tf-state-bucket --location=europe-west1
```
5. **Authentication**:
```bash
   gcloud auth login
   gcloud auth application-default login
```
6. **IAP access** (if using IAP tunnel for SSH):
```bash
   gcloud compute ssh scheduler-vm --zone=me-west1-a --tunnel-through-iap
```

---

## How to run

### 1. Clone / copy this repo
```bash
git clone <your-repo-url>
cd pipeline
```

### 2. Edit `terraform.tfvars`

Set at minimum:
- `project_id` — your GCP project ID
- `region` — e.g. `me-west1`
- `zone` — e.g. `me-west1-a`

Everything else has sensible defaults.

### 3. Edit `backend.tfvars`

Set `bucket` to your state bucket name and `prefix` to a unique path for this
deployment (e.g. `scheduler/dev`).

### 4. Initialise
```bash
terraform init -backend-config=backend.tfvars
```

This downloads the Google provider and configures the GCS backend.

### 5. Plan
```bash
terraform plan
```

Review what will be created. Nothing changes until you apply.

### 6. Apply
```bash
terraform apply
```

Terraform creates the resources. The VM will boot, run the startup script,
install the ticker, and start publishing hourly ticks to Pub/Sub.

### 7. Verify

After apply, check the outputs:
```bash
terraform output
```

You should see the VM name, the service account email, the topic, and the subscription.

To confirm the ticker is running:
```bash
# SSH into the VM via IAP
gcloud compute ssh scheduler-vm --zone=me-west1-a --tunnel-through-iap

# Check the service
sudo systemctl status scheduler-ticker

# Watch the logs live
sudo journalctl -u scheduler-ticker -f
```

To confirm messages are arriving:
```bash
gcloud pubsub subscriptions pull scheduler-ticks-sub --auto-ack --limit=1
```

---

## File-by-file walkthrough

### provider.tf

Declares the `hashicorp/google` provider (version ~> 5.0) and sets the default
project and region. All resources in this configuration will use these unless
explicitly overridden.

### backend.tf

Configures a GCS backend for remote state. The bucket and prefix are **not**
hardcoded here — they come from `backend.tfvars` at `init` time. This is
intentional: it keeps secrets and environment-specific values out of version
control.

### backend.tfvars

Contains only `bucket` and `prefix`. This file is passed to `terraform init`,
not `terraform apply`. It is safe to commit to version control since it contains
no secrets — just a bucket name and a path.

### variables.tf

All input variables. Grouped by concern:
- **Required** (no defaults): `project_id`, `region`, `zone`
- **VM**: name, machine type
- **Schedule**: timezone, start/stop hours
- **Pub/Sub**: topic and subscription names
- **Ticker**: interval in seconds

### main.tf

The heart of the pipeline. It calls each module and passes variables through.
The key thing here is the `startup_script` argument on the VM module — it uses
`templatefile()` to render `startup.sh.tpl` with the topic path and tick
interval. This means the VM knows exactly where to publish without any
hardcoded values.

The `depends_on = [module.service_account]` on the VM module ensures the service
account exists before the VM tries to use it. Without this, the VM might boot
before the SA is ready and fail on first publish.

### startup.sh.tpl

A shell script template (`.tpl` = Terraform template). Terraform fills in the
`${topic_path}`, `${project_id}`, and `${tick_interval}` placeholders at apply
time. The rendered script is passed to the VM as its startup script via metadata.

The script is **idempotent**. It checks for a `.installed` marker file before
doing anything. This means:
- First boot: installs everything, starts the service.
- Every subsequent boot: skips installation, just starts the service.

It writes the Python source files directly onto the VM. In a more mature setup
you would pull these from a GCS bucket or a git repo, but for dev this is the
simplest path with zero external dependencies.

### outputs.tf

Prints useful values after apply: VM name, service account email,
topic/subscription/DLQ IDs. These are also useful for scripting or feeding into
other Terraform configurations.

### terraform.tfvars

Your values. The only file you need to edit before running. Everything here
maps directly to a variable in `variables.tf`.

---

## Tearing down
```bash
terraform destroy
```

This removes everything this configuration created. The GCS state bucket is
not managed by this configuration, so it survives destroy.

---

## Deploying to a second project

This is the whole point of the module structure. To deploy to another project:

1. Copy `pipeline/` to a new directory (or reuse it).
2. Change `terraform.tfvars` — set a different `project_id`, `vm_name`, `topic_name`, and `subscription_name`.
3. Change `backend.tfvars` — set a different `prefix` (e.g. `scheduler/staging`).
4. Run `terraform init -backend-config=backend.tfvars` + `terraform apply`.

Each deployment is fully independent. They share no state, no resources, no
IAM bindings. The modules in `modules/` are read-only — they are not modified
per deployment.

---

## Troubleshooting

| Symptom | Likely cause | Fix |
|---|---|---|
| VM doesn't start | Instance schedule not yet active | Wait — schedules take up to 5 min to activate after creation |
| Ticker service not running | Startup script failed | SSH in via IAP, check `/var/log/syslog` for startup script output |
| No messages in subscription | SA doesn't have pubsub.publisher | Check IAM in the console. The SA email is in `terraform output` |
| "Permission denied" on publish | SA not attached to VM correctly | Re-check `service_account` block in the VM resource |
| Terraform init fails | Bucket doesn't exist or no access | Create the bucket first, or check `gcloud auth` |
| Can't SSH via IAP | IAP API not enabled or no IAM role | Enable IAP API, grant yourself `roles/iap.tunnelResourceAccessor` |