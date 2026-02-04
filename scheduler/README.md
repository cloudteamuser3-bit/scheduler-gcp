# scheduler

The Python application that runs on the VM. It ticks once per hour and
publishes a message to a Pub/Sub topic. That's its entire job.

## File structure
```
scheduler/
├── main.py          — Entry point. Validates config, starts ticker.
├── config.py        — All config, driven by environment variables.
├── ticker.py        — The loop: tick, publish, sleep, repeat.
├── publisher.py     — Pub/Sub client wrapper.
├── requirements.txt — One dependency: google-cloud-pubsub.
└── README.md        — This file.
```

## How it runs

It does not run standalone on your laptop in production. It runs as a
**systemd service** on the VM. The startup script (written by Terraform)
handles installation and registration.

The systemd unit sets the required environment variables and runs
`python3 /opt/scheduler/main.py`.

## Environment variables

| Variable | Required | Description |
|---|---|---|
| `SCHEDULER_TOPIC` | Yes | Full topic path: `projects/<PROJECT>/topics/<TOPIC>` |
| `SCHEDULER_PROJECT_ID` | Yes | Your GCP project ID |
| `SCHEDULER_INTERVAL` | No | Seconds between ticks. Default: `3600` (1 hour) |

## Running locally (for testing)
```bash
pip install -r requirements.txt

export SCHEDULER_TOPIC="projects/my-project/topics/scheduler-ticks"
export SCHEDULER_PROJECT_ID="my-project"
export SCHEDULER_INTERVAL="10"   # 10 seconds for quick testing

python3 main.py
```

You need Application Default Credentials set up locally:
```bash
gcloud auth application-default login
```

## Design decisions

- **One dependency.** `google-cloud-pubsub` is the only pip package.
  Everything else is stdlib.
- **Errors don't crash the loop.** If a publish fails, it logs and waits
  for the next tick. A single failed tick is not worth killing the process.
- **`tick_id` is the ISO timestamp.** It's unique per tick and human-readable.
  Downstream consumers can use it as an idempotency key.
- **No retry logic in the ticker.** Pub/Sub subscription-level retries
  handle redelivery. The ticker's job is fire-and-forget.