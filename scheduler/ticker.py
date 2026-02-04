################################################################################
# scheduler/ticker.py
# The hourly tick loop.
################################################################################

import logging
import time
from datetime import datetime, timezone

from config    import Config
from publisher import Publisher

logger = logging.getLogger(__name__)


class Ticker:
    def __init__(self):
        self.publisher = Publisher(topic=Config.TOPIC)
        self.interval  = Config.INTERVAL_SECONDS

    # ── public ──────────────────────────────────────────────────────────────
    def run(self):
        """Blocking loop. Publishes one tick, sleeps, repeats."""
        logger.info("Ticker started. Interval: %ds. Topic: %s", self.interval, Config.TOPIC)

        while True:
            self._tick()
            logger.info("Sleeping %ds until next tick.", self.interval)
            time.sleep(self.interval)

    # ── private ─────────────────────────────────────────────────────────────
    def _tick(self):
        now = datetime.now(timezone.utc)
        payload = {
            "tick_id":    now.isoformat(),       # unique per tick — used as idempotency key
            "project_id": Config.PROJECT_ID,
            "timestamp":  now.isoformat(),
        }

        try:
            self.publisher.publish(payload)
        except Exception as e:
            # Log and continue. The next tick will fire regardless.
            # If persistent, the VM operator will see it in Cloud Logging.
            logger.error("Failed to publish tick: %s", e, exc_info=True)