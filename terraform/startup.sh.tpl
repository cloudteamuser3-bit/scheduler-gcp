#!/bin/bash
# startup.sh.tpl
# Templated by Terraform. Runs on every VM boot.
# Idempotent: checks if already installed before doing anything.
#
# This script:
#   1. Installs Python deps (once)
#   2. Copies the scheduler app to /opt/scheduler (once)
#   3. Writes and enables a systemd unit (once)
#   4. Starts the ticker service
# ──────────────────────────────────────────────────────────────────────────────

set -e

APP_DIR="/opt/scheduler"
SERVICE_NAME="scheduler-ticker"

# ── 1. Skip if already installed ─────────────────────────────────────────────
if [ -f "$${APP_DIR}/.installed" ]; then
  echo "Scheduler already installed. Starting service."
  systemctl start $${SERVICE_NAME} || true
  exit 0
fi

# ── 2. Install Python and dependencies ───────────────────────────────────────
apt-get update -qq
apt-get install -y -qq python3 python3-pip python3-venv

mkdir -p $${APP_DIR}
python3 -m venv $${APP_DIR}/venv
source $${APP_DIR}/venv/bin/activate

# Copy the scheduler source files onto the VM.
# In a real pipeline you would pull from GCS or a git repo.
# For dev, we write the files inline here.

cat > $${APP_DIR}/requirements.txt << 'REQS'
google-cloud-pubsub>=2.18,<3
REQS

pip install --quiet -r $${APP_DIR}/requirements.txt

# ── 3. Write the Python source files ─────────────────────────────────────────

cat > $${APP_DIR}/config.py << 'PYEOF'
import os

class Config:
    TOPIC              = os.environ.get("SCHEDULER_TOPIC", "")
    INTERVAL_SECONDS   = int(os.environ.get("SCHEDULER_INTERVAL", "3600"))
    PROJECT_ID         = os.environ.get("SCHEDULER_PROJECT_ID", "")

    @classmethod
    def validate(cls):
        if not cls.TOPIC:
            raise ValueError("SCHEDULER_TOPIC is not set.")
        if not cls.PROJECT_ID:
            raise ValueError("SCHEDULER_PROJECT_ID is not set.")
PYEOF

cat > $${APP_DIR}/publisher.py << 'PYEOF'
import json, logging
from google.cloud import pubsub_v1

logger = logging.getLogger(__name__)

class Publisher:
    def __init__(self, topic: str):
        self.client = pubsub_v1.PublisherClient()
        self.topic  = topic

    def publish(self, payload: dict) -> str:
        data   = json.dumps(payload).encode("utf-8")
        future = self.client.publish(self.topic, data)
        mid    = future.result(timeout=10)
        logger.info("Published message %s", mid)
        return mid
PYEOF

cat > $${APP_DIR}/ticker.py << 'PYEOF'
import logging, time
from datetime import datetime, timezone
from config    import Config
from publisher import Publisher

logger = logging.getLogger(__name__)

class Ticker:
    def __init__(self):
        self.publisher = Publisher(topic=Config.TOPIC)
        self.interval  = Config.INTERVAL_SECONDS

    def run(self):
        logger.info("Ticker started. Interval: %ds", self.interval)
        while True:
            self._tick()
            logger.info("Sleeping %ds", self.interval)
            time.sleep(self.interval)

    def _tick(self):
        now = datetime.now(timezone.utc)
        try:
            self.publisher.publish({
                "tick_id":    now.isoformat(),
                "project_id": Config.PROJECT_ID,
                "timestamp":  now.isoformat(),
            })
        except Exception as e:
            logger.error("Publish failed: %s", e, exc_info=True)
PYEOF

cat > $${APP_DIR}/main.py << 'PYEOF'
import logging, sys
from config import Config
from ticker import Ticker

logging.basicConfig(level=logging.INFO, format="%(asctime)s [%(levelname)s] %(name)s: %(message)s", stream=sys.stdout)

def main():
    try:
        Config.validate()
    except ValueError as e:
        logging.critical("Config error: %s", e)
        sys.exit(1)
    Ticker().run()

if __name__ == "__main__":
    main()
PYEOF

# ── 4. Write the systemd unit ────────────────────────────────────────────────

cat > /etc/systemd/system/$${SERVICE_NAME}.service << UNITEOF
[Unit]
Description=Scheduler Ticker
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
WorkingDirectory=$${APP_DIR}
ExecStart=$${APP_DIR}/venv/bin/python3 $${APP_DIR}/main.py
Restart=always
RestartSec=10

# Environment — injected by Terraform at template time
Environment="SCHEDULER_TOPIC=${topic_path}"
Environment="SCHEDULER_PROJECT_ID=${project_id}"
Environment="SCHEDULER_INTERVAL=${tick_interval}"

[Install]
WantedBy=multi-user.target
UNITEOF

systemctl daemon-reload
systemctl enable $${SERVICE_NAME}
systemctl start  $${SERVICE_NAME}

# ── 5. Mark as installed ─────────────────────────────────────────────────────
touch $${APP_DIR}/.installed

echo "Scheduler installation complete."