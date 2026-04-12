"""Telegram Bot API client."""

import logging

import requests

logger = logging.getLogger("bramble-agent.tg")


class TelegramClient:
    """Thin wrapper around the Telegram Bot API."""

    BASE_URL = "https://api.telegram.org/bot{token}"

    def __init__(self, bot_token: str, chat_id: str) -> None:
        self.api_url = self.BASE_URL.format(token=bot_token)
        self.chat_id = chat_id

    def send_message(self, text: str) -> dict:
        """Send a text message to the configured chat."""
        resp = requests.post(
            f"{self.api_url}/sendMessage",
            json={
                "chat_id": self.chat_id,
                "text": text,
                "parse_mode": "Markdown",
            },
            timeout=10,
        )
        resp.raise_for_status()
        logger.info("Telegram message sent: %s", text[:50])
        return resp.json()
