# Portainer

## Overview

Portainer is the Docker management web UI for the Bramble Raspberry Pi 5 home
server. It has read/write access to the Docker socket and stores its state in a
named Docker volume.

## Configuration

- `container_name`: `bramble-portainer`
- `image`: `docker.io/portainer/portainer-ce:latest`
- `restart`: `unless-stopped`
- No environment variables are required.

## Ports

- `9443:9443` — HTTPS web UI

## Volumes

- `/var/run/docker.sock:/var/run/docker.sock` — Docker socket access
- `portainer_data:/data` — persistent Portainer data

## First-Time Setup

On first access, Portainer prompts you to create an admin user with a
username and password.

## Remote Access

- Tailscale route: `/portainer` → `https://127.0.0.1:9443`
- Validation check: Portainer responding at
  `https://localhost:9443`

## Troubleshooting

- Confirm Docker is running and the socket mount is present.
- If the UI is unreachable, check that port `9443` is published and not
  blocked locally.
- If Portainer loses state, verify the `portainer_data` volume still exists.

## Related

- [Watchtower](watchtower.md)
- [Glances](glances.md)
