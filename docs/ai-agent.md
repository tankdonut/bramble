# AI Agent

## Overview

The AI Agent is a lightweight Python service that polls the Home Assistant
REST API on a 5-minute schedule and sends Telegram alerts when HA is
unreachable or entity states change. It runs as a standalone container with
no exposed ports — its only outputs are Telegram messages.

## Configuration

- `container_name`: `bramble-ai-agent`
- `build`: `./ai-agent` (Dockerfile)
- `restart`: `unless-stopped`
- `depends_on`: `homeassistant`
- `logging`: `json-file`, 10 MB max-size, 3 files

The container image is based on `python:3.12-slim`. It copies in
`requirements.txt` and the `agent/` directory, then runs
`python -m agent.main`.

## Environment Variables

| Variable | Required | Default | Description |
|---|---|---|---|
| `HA_URL` | no | `http://homeassistant:8123` | Home Assistant REST API URL |
| `HA_TOKEN` | yes | — | Home Assistant Long-Lived Access Token |
| `TELEGRAM_BOT_TOKEN` | yes | — | Bot token from @BotFather |
| `TELEGRAM_CHAT_ID` | yes | — | Chat ID from @userinfobot |
| `TZ` | no | `UTC` | Container timezone |
| `LOG_LEVEL` | no | `INFO` | Python log level |

## Architecture

The service lives in `ai-agent/agent/` with four modules:

- **config.py** — Frozen dataclass `Settings` that reads all configuration
  from environment variables. Fails fast if required variables are missing.
- **main.py** — Scheduler entry point. Uses the `schedule` library to run an
  initial check at startup, then every 5 minutes. Sends a startup message
  to Telegram on launch.
- **ha_client.py** — `HomeAssistantClient` class wrapping
  `requests.Session` with Bearer token auth. Methods:
  `get_system_status` (`GET /api/`), `get_states` (`GET /api/states`),
  `get_entity` (`GET /api/states/{entity_id}`).
- **telegram_client.py** — `TelegramClient` class that posts to
  `https://api.telegram.org/bot{token}/sendMessage` with `chat_id`,
  `text`, and `parse_mode=Markdown`.

Dependencies are minimal: `requests` for HTTP, `schedule` for the polling
loop, `python-dotenv` for local development.

## Schedule

1. On startup, the agent sends a "Bramble AI Agent online" message to
   Telegram and runs an initial HA status check.
2. Every 5 minutes, it polls Home Assistant for system status and entity
   state changes.
3. If HA is unreachable or a status change is detected, a Telegram alert
   is sent immediately.

## Troubleshooting

### No startup message on Telegram

Verify `TELEGRAM_BOT_TOKEN` and `TELEGRAM_CHAT_ID` are correct. Check
container logs with `docker logs bramble-ai-agent`.

### Agent reports HA unreachable

Confirm the `homeassistant` container is running and healthy. Check that
`HA_URL` resolves from inside the agent container (default
`http://homeassistant:8123` uses Docker DNS).

### Agent crashes on start

Likely a missing required environment variable. Check logs for `Settings`
validation errors.

### Stale alerts or no alerts

Ensure the container is running (`docker ps`) and not in a restart loop.
Check `LOG_LEVEL=DEBUG` for detailed polling output.

## Related

- [Home Assistant](home-assistant.md)
