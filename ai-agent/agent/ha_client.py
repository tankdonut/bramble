"""Home Assistant REST API client."""

import logging

import requests

logger = logging.getLogger("bramble-agent.ha")


class HomeAssistantClient:
    """Thin wrapper around the HA REST API."""

    def __init__(self, base_url: str, token: str) -> None:
        self.base_url = base_url.rstrip("/")
        self.session = requests.Session()
        self.session.headers.update(
            {
                "Authorization": f"Bearer {token}",
                "Content-Type": "application/json",
            }
        )

    def get_system_status(self) -> dict:
        """GET /api/ — returns HA instance info."""
        resp = self.session.get(f"{self.base_url}/api/", timeout=10)
        resp.raise_for_status()
        return resp.json()

    def get_states(self) -> list[dict]:
        """GET /api/states — returns all entity states."""
        resp = self.session.get(f"{self.base_url}/api/states", timeout=30)
        resp.raise_for_status()
        return resp.json()

    def get_entity(self, entity_id: str) -> dict:
        """GET /api/states/<entity_id> — returns single entity state."""
        resp = self.session.get(
            f"{self.base_url}/api/states/{entity_id}", timeout=10
        )
        resp.raise_for_status()
        return resp.json()
