"""Configuration loaded from environment variables."""

from dataclasses import dataclass

import os


@dataclass(frozen=True)
class Settings:
    ha_url: str
    ha_token: str
    telegram_bot_token: str
    telegram_chat_id: str
    log_level: str

    def __init__(self) -> None:
        object.__setattr__(self, "ha_url", os.environ["HA_URL"])
        object.__setattr__(self, "ha_token", os.environ["HA_TOKEN"])
        object.__setattr__(self, "telegram_bot_token", os.environ["TELEGRAM_BOT_TOKEN"])
        object.__setattr__(self, "telegram_chat_id", os.environ["TELEGRAM_CHAT_ID"])
        object.__setattr__(
            self, "log_level", os.environ.get("LOG_LEVEL", "INFO")
        )


settings = Settings()
