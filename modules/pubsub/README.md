# Module: pubsub

Creates a Pub/Sub topic, a pull subscription, and a dead letter topic.
The ticker VM publishes hourly messages to the topic. Downstream workers
subscribe and pull.

## What it creates

| Resource | Description |
|---|---|
| `google_pubsub_topic.main` | The main tick topic |
| `google_pubsub_subscription.main` | Pull subscription with DLQ wired in |
| `google_pubsub_topic.dlq` | Dead letter topic for failed messages |

## Cost (dev)

Pub/Sub pricing is per-message. At 24 messages/day (hourly tick, 12h VM uptime)
you will pay effectively **$0.00/mo** — the free tier covers 10 million messages/month.

## Usage
```hcl
module "pubsub" {
  source = "../modules/pubsub"

  project_id        = var.project_id
  topic_name        = "scheduler-ticks"
  subscription_name = "scheduler-ticks-sub"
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
output "topic_name" {
  value = module.pubsub.topic_name
}

output "dlq_topic_name" {
  value = module.pubsub.dlq_topic_name
}
```

### example.tfvars
```hcl
project_id = "my-dev-project-123"
```

## Notes

- The subscription is a **pull** subscription. Workers must actively call `pull()`
  to receive messages. If you need push (HTTP endpoint), add a `push_config` block
  to the subscription resource.
- `max_delivery_attempts = 5` means after 5 failed pulls the message moves to DLQ.
  Adjust as needed.
- The DLQ topic is named `<topic_name>-dlq` automatically.