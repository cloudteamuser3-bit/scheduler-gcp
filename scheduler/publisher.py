################################################################################
# scheduler/publisher.py
# Thin wrapper around the Pub/Sub client.
################################################################################

import json
import logging

from google.cloud import pubsub_v1

logger = logging.getLogger(__name__)


class Publisher:
    def __init__(self, topic: str):
        """
        topic: full topic path, e.g. projects/my-project/topics/scheduler-ticks
        """
        self.client = pubsub_v1.PublisherClient()
        self.topic  = topic

    def publish(self, payload: dict) -> str:
        """
        Publishes a single message. Payload is serialised to JSON.
        Returns the message ID on success.
        Raises on failure (let the caller decide retry strategy).
        """
        data = json.dumps(payload).encode("utf-8")
        future = self.client.publish(self.topic, data)
        message_id = future.result(timeout=10)  # blocks up to 10s
        logger.info("Published message %s", message_id)
        return message_id