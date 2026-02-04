################################################################################
# scheduler/main.py
# Entry point. Validates config, starts the ticker.
################################################################################

import logging
import sys

from config import Config
from ticker import Ticker

################################################################################
# Logging setup — structured enough for Cloud Logging to pick up.
################################################################################
logging.basicConfig(
    level   = logging.INFO,
    format  = "%(asctime)s [%(levelname)s] %(name)s: %(message)s",
    stream  = sys.stdout,
)


def main():
    try:
        Config.validate()
    except ValueError as e:
        logging.critical("Configuration error: %s", e)
        sys.exit(1)

    ticker = Ticker()
    ticker.run()  # blocks forever


if __name__ == "__main__":
    main()
```

## scheduler/requirements.txt
```
google-cloud-pubsub>=2.18,<3