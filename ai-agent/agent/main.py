"""Bramble AI Agent - Home Assistant monitor + Telegram notifier."""

import logging
import os
import time

import schedule

from agent.config import settings
from agent.ha_client import HomeAssistantClient
from agent.telegram_client import TelegramClient

logging.basicConfig(
    level=getattr(logging, settings.log_level, logging.INFO),
    format="%(asctime)s [%(levelname)s] %(name)s: %(message)s",
)
logger = logging.getLogger("bramble-agent")


def check_ha_status(ha: HomeAssistantClient, tg: TelegramClient) -> None:
    """Poll HA for status changes and notify via Telegram."""
    try:
        status = ha.get_system_status()
        logger.info("HA status: %s", status)
    except Exception as exc:
        logger.error("Failed to poll HA: %s", exc)
        tg.send_message(f"⚠️ Bramble: HA unreachable — {exc}")


def main() -> None:
    logger.info("Bramble AI Agent starting...")
    logger.info("HA URL: %s", settings.ha_url)

    ha = HomeAssistantClient(settings.ha_url, settings.ha_token)
    tg = TelegramClient(settings.telegram_bot_token, settings.telegram_chat_id)

    # Initial check
    check_ha_status(ha, tg)

    # Schedule regular checks
    schedule.every(5).minutes.do(check_ha_status, ha=ha, tg=tg)

    tg.send_message("🌱 Bramble AI Agent online")

    while True:
        schedule.run_pending()
        time.sleep(1)


if __name__ == "__main__":
    main()
