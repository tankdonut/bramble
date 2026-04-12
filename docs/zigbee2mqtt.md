# Zigbee2MQTT

## Overview

Zigbee2MQTT bridges Zigbee devices to MQTT for the Bramble home server.
It runs in Docker on the Raspberry Pi 5, publishes device state and events
to Mosquitto on the `zigbee2mqtt` topic, and exposes the web frontend on
port `8080`. Home Assistant auto-discovers devices via `homeassistant: true`.

## Configuration

Key runtime settings live in `zigbee2mqtt/data/configuration.yaml`:

- `mqtt.server`: `mqtt://mosquitto:1883`
- `mqtt.base_topic`: `zigbee2mqtt`
- `serial.port`: `/dev/ttyACM0`
- `advanced.network_key`: generated automatically
- `advanced.log_level`: `info`
- `advanced.log_output`: `console`
- `frontend.port`: `8080`
- `frontend.host`: `0.0.0.0`
- `homeassistant`: `true`

## Environment Variables

| Variable | Default | Purpose |
| --- | --- | --- |
| `TZ` | `UTC` | Container timezone |
| `ZIGBEE_DEVICE` | `/dev/ttyUSB0` | Host device path for container |

## Ports

| Host | Container | Purpose |
| --- | --- | --- |
| `8080` | `8080` | Zigbee2MQTT frontend UI |

## Volumes

| Host path | Container path | Purpose |
| --- | --- | --- |
| `./zigbee2mqtt/data` | `/app/data` | Persistent data and config |
| `/run/udev` | `/run/udev:ro` | Read-only udev for devices |

## Device Passthrough

The Zigbee coordinator dongle is passed into the container as:

- Host: `${ZIGBEE_DEVICE:-/dev/ttyUSB0}`
- Container: `/dev/ttyACM0`

On this setup, `setup.sh` checks for `/dev/ttyUSB0` or `/dev/ttyACM0` and
adds the user to the `dialout` group so the host can access the serial device.

## Frontend

The UI is available at:

- Local: `http://127.0.0.1:8080`
- Tailscale route: `/zigbee`

## Troubleshooting

- If the container cannot find the dongle, confirm the host device exists as
  `/dev/ttyUSB0` or `/dev/ttyACM0` and set `ZIGBEE_DEVICE` if needed.
- If Zigbee2MQTT cannot talk to Mosquitto, verify the `mosquitto` service is
  healthy and reachable on `mqtt://mosquitto:1883`.
- If permissions fail on the serial device, make sure the host user is in
  `dialout` and the device is present before starting the stack.
- If devices are not discovered in Home Assistant, confirm `homeassistant: true`
  is still set and that MQTT discovery is enabled on the Home Assistant side.

## Related

- [Home Assistant](home-assistant.md)
- [Mosquitto](mosquitto.md)
