# Home Assistant

## Overview

Home Assistant is the central automation hub for Bramble. It receives MQTT
messages from Mosquitto (fed by Zigbee2MQTT) and exposes a REST API that the
AI agent polls on a 5-minute schedule.

The container runs with `network_mode: host` and `privileged: true` to support
mDNS device discovery and hardware access (Bluetooth, USB dongles).

## Configuration

Service name in `docker-compose.yml`: `homeassistant`

- **Image:** `ghcr.io/home-assistant/home-assistant:stable`
- **Restart policy:** `unless-stopped`
- **Network:** host (required for mDNS/discovery)
- **Privileged:** true
- **Depends on:** `mosquitto` (healthy)

Configuration files live in `./homeassistant/` and map to `/config` inside the
container. D-Bus is mounted read-only at `/run/dbus` for system integration.

Logging is set to `json-file` with a 10MB max-size and 3-file rotation to
protect the NVMe SSD.

## Environment Variables

| Variable | Required | Default | Description |
|---|---|---|---|
| `HA_TOKEN` | yes | — | Long-Lived Access Token. Profile → Security → Tokens |
| `HA_URL` | no | `http://homeassistant:8123` | Internal URL for API access |
| `TZ` | no | `UTC` | Container timezone |

## Ports

Uses host networking — no port mapping needed.

| Port | Protocol | Purpose |
|---|---|---|
| 8123 | HTTP | Web UI and REST API |

## Volumes

| Host path | Container path | Description |
|---|---|---|
| `./homeassistant` | `/config` | HA config (automations, integrations) |
| `/run/dbus` | `/run/dbus:ro` | System D-Bus (read-only) |

## Health Checks

Docker health checks are not defined in the compose file. Use the validation
script instead:

```bash
./scripts/validate.sh
```

This checks that Home Assistant is responding at `${HA_URL}/api/` and returns
HTTP 200.

To check manually:

```bash
curl -s -o /dev/null -w "%{http_code}" \
  -H "Authorization: Bearer ${HA_TOKEN}" \
  "${HA_URL}/api/"
```

Expected response: `200`.

## Backups

```bash
./scripts/backup.sh
```

This stops the Home Assistant container before taking a snapshot for data
consistency, then restarts it. Backups are tarred config directories rotated
to keep the last 10.

## Troubleshooting

### Container won't start after update

HA sometimes fails on first boot after an image update. Check logs:

```bash
docker logs bramble-ha --tail 50
```

Common fix: clear the `.storage` onboarding cache only if you're setting up
fresh. Do not delete it on an existing install.

### Devices not discovered

mDNS requires host networking. If the container is accidentally set to bridge
mode, Zigbee and Cast devices will not be found. Verify `network_mode: host`
in `docker-compose.yml`.

### API returning 401

`HA_TOKEN` is invalid or expired. Regenerate from Profile → Security →
Long-Lived Access Tokens. Update `.env` and restart:

```bash
docker compose restart homeassistant
```

### Container logs eating disk

Logging limits are enforced in compose (10MB, 3 files). If logs grow beyond
this, check that the container was started with the compose file:

```bash
docker inspect bramble-ha --format '{{.HostConfig.LogConfig}}'
```

Should show `json-file` with configured limits.

## Related

- [Mosquitto](mosquitto.md) — MQTT broker feeding HA device data
- [Zigbee2MQTT](zigbee2mqtt.md) — Zigbee bridge publishing to Mosquitto
- [AI Agent](ai-agent.md) — Polls HA REST API and sends Telegram alerts
