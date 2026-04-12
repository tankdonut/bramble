# Glances

## Overview

Glances is the Bramble system monitoring dashboard. It runs on the Raspberry
Pi 5 host network and host PID namespace so it can see host-level CPU,
memory, disk, process, network, and Docker container activity.

It is especially useful on this Pi 5 setup for checking thermals, NVMe health,
and SSD wear without logging into the host directly.

## Configuration

- `container_name`: `bramble-glances`
- `image`: `docker.io/nicolargo/glances:latest`
- `restart`: `unless-stopped`
- `network_mode`: `host`
- `pid`: `host`
- `environment`: `GLANCES_OPT="-w"`
- Custom environment variables: none

The `-w` option starts Glances in web server mode.

## Ports

- `61208` — Glances web UI on the host network

## Volumes

- `/var/run/docker.sock:/var/run/docker.sock:ro` — read-only Docker API
  access for container stats
- `/:/rootfs:ro` — read-only host filesystem mount for disk and filesystem
  metrics

## Remote Access

- Tailscale route: `/glances`
- Internal target: `http://127.0.0.1:61208`

## Monitoring Details

Glances provides a quick view of:

- CPU load and per-core usage
- Memory and swap usage
- Disk capacity and filesystem usage
- Network throughput and interface stats
- Docker container resource usage
- Host process activity via the PID namespace

On this Raspberry Pi 5 with active cooling and an NVMe SSD via M.2 HAT+, it is
the fastest way to spot thermal throttling, storage pressure, or a noisy
container before it becomes a problem.

## Troubleshooting

- If the UI is unavailable, confirm the container is running and that port
  `61208` is not in use by another service.
- If Docker stats are missing, verify the Docker socket mount is present and
  readable.
- If disk usage looks wrong, confirm the `/` mount to `/rootfs` is still
  read-only and intact.
- If host processes are missing, check that `pid: host` is still set.

## Related

- [Portainer](portainer.md)
