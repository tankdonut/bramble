#!/usr/bin/env bash
# Bramble initial setup script
# Run on fresh Raspberry Pi OS Lite 64-bit
set -euo pipefail

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

info()  { echo -e "${GREEN}[bramble]${NC} $*"; }
warn()  { echo -e "${YELLOW}[bramble]${NC} $*"; }

# ─── Pre-flight ─────────────────────────────────────────────────
if [ ! -f .env ]; then
    if [ -f .env.example ]; then
        cp .env.example .env
        warn ".env created from .env.example"
    else
        warn "No .env.example found. Create .env manually."
    fi
    echo ""
    echo "  Edit .env with your tokens before running setup:"
    echo "    HA_TOKEN            — Home Assistant Long-Lived Access Token"
    echo "    TELEGRAM_BOT_TOKEN  — From @BotFather (/newbot)"
    echo "    TELEGRAM_CHAT_ID    — From @userinfobot"
    echo "    TAILNET_HOSTNAME    — Hostname for Tailscale (default: bramble)"
    echo ""
    echo "  Then re-run: ./scripts/setup.sh"
    exit 1
fi

# ─── Prerequisites ──────────────────────────────────────────────
info "Updating system packages..."
sudo apt-get update && sudo apt-get upgrade -y

info "Installing Docker..."
curl -fsSL https://get.docker.com | sudo sh
sudo usermod -aG docker "$USER"

info "Installing Docker Compose..."
sudo apt-get install -y docker-compose-plugin

# ─── Tailscale ──────────────────────────────────────────────────
info "Installing Tailscale..."
curl -fsSL https://tailscale.com/install.sh | sudo sh

info "Authenticating Tailscale..."
read -rp "Log in to your Tailscale account now? [Y/n] " confirm
if [[ "${confirm,,}" != "n" ]]; then
    sudo tailscale up --hostname="${TAILNET_HOSTNAME:-bramble}" --ssh
    info "Tailscale IP: $(tailscale ip -4)"
    info "MagicDNS: bramble (accessible from your tailnet)"
fi

# ─── Mosquitto password (optional) ─────────────────────────────
info "To set up MQTT authentication later, run:"
info "  docker exec -it bramble-mosquitto mosquitto_passwd -c /mosquitto/config/passwd <username>"

# ─── Permissions ────────────────────────────────────────────────
info "Setting directory permissions..."
mkdir -p homeassistant mosquitto/{config,data,log} zigbee2mqtt/data data/backups

# ─── Zigbee dongle ─────────────────────────────────────────────
if [ -e /dev/ttyUSB0 ] || [ -e /dev/ttyACM0 ]; then
    info "Zigbee dongle detected."
    sudo usermod -aG dialout "$USER"
else
    warn "No Zigbee dongle detected at /dev/ttyUSB0 or /dev/ttyACM0."
    warn "Set ZIGBEE_DEVICE in .env when you plug one in."
fi

# ─── Launch stack ───────────────────────────────────────────────
info "Starting containers..."
docker compose up -d

info "Setup complete. Running validation..."
exec "$(dirname "$0")/validate.sh"
