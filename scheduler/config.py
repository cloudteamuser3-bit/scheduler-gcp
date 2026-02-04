################################################################################
# scheduler/config.py
# All configuration. Driven by environment variables.
# Set these in the systemd unit or in the startup script.
################################################################################

import os


class Config:
    # The Pub/Sub topic to publish tick messages to.
    # Format: projects/<PROJECT_ID>/topics/<TOPIC_NAME>
    TOPIC = os.environ.get("SCHEDULER_TOPIC", "")

    # How many seconds between ticks. 3600 = 1 hour.
    INTERVAL_SECONDS = int(os.environ.get("SCHEDULER_INTERVAL", "3600"))

    # GCP project ID (used for logging context, not auth — auth comes from the VM's SA).
    PROJECT_ID = os.environ.get("SCHEDULER_PROJECT_ID", "")

    @classmethod
    def validate(cls):
        """Raises ValueError if required config is missing."""
        if not cls.TOPIC:
            raise ValueError("SCHEDULER_TOPIC is not set. Required.")
        if not cls.PROJECT_ID:
            raise ValueError("SCHEDULER_PROJECT_ID is not set. Required.")