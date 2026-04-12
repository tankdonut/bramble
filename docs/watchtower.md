# Watchtower

## Overview

Watchtower is the automated image update service for the Bramble home server.
It watches running containers, checks for newer image versions, and applies
updates on a schedule with a built-in cooldown window for supply-chain
protection.

It runs headless with no exposed ports and uses the Docker socket to manage
containers on the host.

## Configuration

Container settings:

- `container_name: bramble-watchtower`
- `image: docker.io/nickfedor/watchtower:latest`
- `restart: unless-stopped`
- `volumes: /var/run/docker.sock:/var/run/docker.sock`
- logging: `json-file`, `10m` max size, `3` files

## Environment Variables

| Variable | Default | Description |
| --- | --- | --- |
| `TZ` | `UTC` | Sets the timezone used by the cron schedule. |
| `WATCHTOWER_SCHEDULE` | `0 0 4 * * *` | Daily check at 04:00. |
| `WATCHTOWER_CLEANUP` | `true` | Deletes unused images after updating. |
| `WATCHTOWER_COOLDOWN_DELAY` | `7d` | Waits 7 days before allowing an update. |
| `WATCHTOWER_NOTIFICATIONS` | `email` | Enables email notifications. |

## Schedule

Watchtower checks for updates nightly at 04:00 using the cron expression
`0 0 4 * * *`.

## Update Policy

Updates are intentionally delayed by 7 days after an image appears on the
registry. This reduces exposure to fresh supply-chain issues by avoiding
immediate adoption of newly published images. Only images that have aged past
the cooldown window are eligible for automated rollout.

## Notifications

Email notifications are enabled through `WATCHTOWER_NOTIFICATIONS=email`.
Use this to confirm successful updates, skipped updates, and failures without
needing a UI.

## Troubleshooting

- No updates are applied: confirm the target image is older than 7 days and
  that the container is running.
- No notifications received: verify email delivery settings for the Watchtower
  runtime and host.
- Permission or socket errors: ensure `/var/run/docker.sock` is mounted and
  accessible.
- Schedule seems off: check `TZ` and confirm it matches the host’s intended
  timezone.

## Related

- [Portainer](portainer.md)
