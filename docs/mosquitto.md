# Mosquitto

## Overview

Eclipse Mosquitto is the central MQTT broker for the Bramble home server.
It runs in Docker on the Raspberry Pi 5 and routes messages between
Zigbee2MQTT (publisher) and Home Assistant (subscriber). The AI agent
depends on it indirectly through Home Assistant. Both native MQTT and
WebSocket listeners are enabled.

## Configuration

Key settings in `mosquitto/config/mosquitto.conf`:

- `persistence`: `true` — retains messages across restarts
- `persistence_location`: `/mosquitto/data/`
- `log_dest`: `file /mosquitto/log/mosquitto.log`
- `log_type`: `error`, `warning`, `notice`, `information`
- `allow_anonymous`: `true` (see Authentication below)

## Ports

| Host | Container | Protocol | Purpose |
| --- | --- | --- | --- |
| `1883` | `1883` | MQTT | Native MQTT listener |
| `9001` | `9001` | WebSocket | WebSocket listener |

## Volumes

| Host path | Container path | Purpose |
| --- | --- | --- |
| `./mosquitto/config` | `/mosquitto/config` | Configuration files |
| `./mosquitto/data` | `/mosquitto/data` | Persistent message store |
| `./mosquitto/log` | `/mosquitto/log` | Log files |

## Health Checks

The container self-checks by publishing a test message every 30 seconds:

```bash
mosquitto_pub -h localhost -t healthcheck -m ok
```

- Interval: 30s
- Timeout: 10s
- Retries: 3

`validate.sh` also confirms port `1883` is open on the host.

## Authentication

Currently running with `allow_anonymous true` and the `password_file` line
commented out. **Lock this down before exposing the broker beyond the local
network.**

To enable authentication:

```bash
docker exec -it bramble-mosquitto mosquitto_passwd -c \
  /mosquitto/config/passwd <username>
```

Then uncomment `password_file /mosquitto/config/passwd` in `mosquitto.conf`,
set `allow_anonymous false`, and restart the container.

## Troubleshooting

- If Zigbee2MQTT or Home Assistant cannot connect, check
  `docker compose logs mosquitto` for connection errors and confirm the
  broker container is healthy.
- If the health check fails, ensure port `1883` is not blocked by a
  firewall and the container is running (`docker compose ps mosquitto`).
- If authentication errors appear after enabling passwords, verify the
  `passwd` file path in `mosquitto.conf` matches the mount and restart the
  container.
- For verbose debugging, temporarily add `log_type debug` to
  `mosquitto.conf` and reload.

## Related

- [Home Assistant](home-assistant.md)
- [Zigbee2MQTT](zigbee2mqtt.md)
