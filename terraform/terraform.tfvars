project_id = "your-actual-gcp-project-id"  # Replace with your real project ID
region     = "me-west1"
zone       = "me-west1-a"

vm_name      = "scheduler-vm"
machine_type = "e2-micro"

timezone   = "Asia/Jerusalem"
start_hour = 10
stop_hour  = 22

topic_name        = "scheduler-ticks"
subscription_name = "scheduler-ticks-sub"

tick_interval_seconds = 3600