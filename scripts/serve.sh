#!/usr/bin/env bash
# Bramble Tailscale Serve setup
# Exposes local services via HTTPS on your tailnet
set -euo pipefail

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

info()  { echo -e "${GREEN}[serve]${NC} $*"; }
warn()  { echo -e "${YELLOW}[serve]${NC} $*"; }
error() { echo -e "${RED}[serve]${NC} $*"; exit 1; }

DOMAIN=$(tailscale status --json 2>/dev/null | grep -o '"DNSName":"[^"]*"' | head -1 | cut -d'"' -f4 || true)

if [ -z "$DOMAIN" ]; then
    error "Not connected to Tailscale. Run 'sudo tailscale up' first."
fi

info "Tailnet domain: ${DOMAIN}"
echo ""

# ─── Confirm services ───────────────────────────────────────────
declare -A ROUTES=(
    ["/ha"]="http://127.0.0.1:8123"
    ["/portainer"]="https://127.0.0.1:9443"
    ["/zigbee"]="http://127.0.0.1:8080"
    ["/glances"]="http://127.0.0.1:61208"
)

info "Will configure the following routes:"
echo ""
for path in $(echo "${!ROUTES[@]}" | tr ' ' '\n' | sort); do
    echo "  https://${DOMAIN}${path} → ${ROUTES[$path]}"
done
echo ""

read -rp "Configure all routes? [Y/n] " confirm
if [[ "${confirm,,}" == "n" ]]; then
    info "Aborted."
    exit 0
fi

# ─── Apply routes ───────────────────────────────────────────────
for path in $(echo "${!ROUTES[@]}" | tr ' ' '\n' | sort); do
    dest="${ROUTES[$path]}"
    info "Setting ${path} → ${dest}"
    sudo tailscale serve --bg --set-path "${path}" "${dest}" 2>/dev/null || {
        warn "Failed to set ${path}. It may already be configured. Trying reset..."
        sudo tailscale serve reset "${path}" 2>/dev/null
        sudo tailscale serve --bg --set-path "${path}" "${dest}"
    }
done

echo ""
info "Tailscale Serve configured!"
echo ""
info "Your services are now available at:"
for path in $(echo "${!ROUTES[@]}" | tr ' ' '\n' | sort); do
    echo "  https://${DOMAIN}${path}"
done
echo ""
info "Manage routes anytime with: sudo tailscale serve status"
info "Remove a route with:        sudo tailscale serve reset <path>"
info "Enable public access with:  sudo tailscale funnel --bg --set-path <path> <dest>"
