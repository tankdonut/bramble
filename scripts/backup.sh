#!/usr/bin/env bash
# Bramble backup script
# Stops HA, snapshots config dirs, restarts HA
set -euo pipefail

BACKUP_DIR="data/backups"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_FILE="${BACKUP_DIR}/bramble_${TIMESTAMP}.tar.gz"

# Keep last N backups
KEEP_COUNT=10

echo "[bramble] Starting backup..."

# Stop HA for consistent snapshot
docker compose stop homeassistant

# Create backup
tar czf "$BACKUP_FILE" \
    homeassistant/ \
    mosquitto/config/ \
    zigbee2mqtt/data/configuration.yaml \
    .env \
    docker-compose.yml

# Restart HA
docker compose start homeassistant

# Rotate old backups
find "${BACKUP_DIR}" -name 'bramble_*.tar.gz' -printf '%T@ %p\0' \
    | sort -zrn \
    | tail -z -n +"$((KEEP_COUNT + 1))" \
    | cut -z -d' ' -f2- \
    | xargs -0 -r rm

SIZE=$(du -h "$BACKUP_FILE" | cut -f1)
echo "[bramble] Backup complete: ${BACKUP_FILE} (${SIZE})"
