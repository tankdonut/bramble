#!/usr/bin/env bash
# Bramble post-deploy validation
# Checks that all services are healthy and reachable
set -euo pipefail

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

PASS=0
FAIL=0
WARN=0

pass() { echo -e "  ${GREEN}✓${NC} $*"; ((PASS++)); }
fail() { echo -e "  ${RED}✗${NC} $*"; ((FAIL++)); }
warn() { echo -e "  ${YELLOW}!${NC} $*"; ((WARN++)); }

echo ""
echo "══════════════════════════════════════════"
echo "  Bramble Validation"
echo "══════════════════════════════════════════"
echo ""

# ─── Environment ────────────────────────────────────────────────
echo "[env] .env file"
if [ -f .env ]; then
    pass ".env exists"
else
    fail ".env missing — copy from .env.example and fill in tokens"
fi

echo "[env] required variables"
for var in HA_TOKEN TELEGRAM_BOT_TOKEN TELEGRAM_CHAT_ID; do
    if grep -q "^${var}=your_" .env 2>/dev/null || ! grep -q "^${var}=" .env 2>/dev/null; then
        fail "${var} not set (still has placeholder or missing)"
    else
        pass "${var} is set"
    fi
done

echo ""

# ─── Docker ─────────────────────────────────────────────────────
echo "[docker] daemon"
if docker info &>/dev/null; then
    pass "Docker daemon is running"
else
    fail "Docker daemon is not running"
fi

echo "[docker] containers"
for svc in homeassistant mosquitto zigbee2mqtt ai-agent portainer watchtower glances; do
    name="bramble-${svc//_/-}"
    status=$(docker inspect -f '{{.State.Status}}' "$name" 2>/dev/null || echo "missing")
    case "$status" in
        running) pass "$name is running" ;;
        missing) fail "$name does not exist — did you run 'docker compose up -d'?" ;;
        *)       fail "$name is $status" ;;
    esac
done

echo ""

# ─── Network ────────────────────────────────────────────────────
echo "[tailscale] connectivity"
if command -v tailscale &>/dev/null; then
    ts_status=$(tailscale status --json 2>/dev/null || echo "{}")
    if echo "$ts_status" | grep -q '"Online":true'; then
        pass "Tailscale is online"
        ts_ip=$(tailscale ip -4 2>/dev/null || echo "unknown")
        pass "Tailscale IP: ${ts_ip}"
    else
        fail "Tailscale is not connected — run 'sudo tailscale up'"
    fi
else
    warn "Tailscale not installed — run setup.sh first"
fi

echo ""

# ─── Services ───────────────────────────────────────────────────
echo "[services] HTTP health checks"
HA_URL="${HA_URL:-http://localhost:8123}"

if curl -sf -o /dev/null --max-time 5 "${HA_URL}/api/"; then
    pass "Home Assistant is responding"
else
    warn "Home Assistant not responding at ${HA_URL} (may still be starting up)"
fi

if curl -sf -o /dev/null --max-time 5 "http://localhost:1883"; then
    pass "Mosquitto MQTT port is open"
else
    warn "Mosquitto not responding on port 1883"
fi

if curl -skf -o /dev/null --max-time 5 "https://localhost:9443"; then
    pass "Portainer is responding"
else
    warn "Portainer not responding at https://localhost:9443"
fi

echo ""

# ─── Storage ────────────────────────────────────────────────────
echo "[storage] disk usage"
df -h / | tail -1 | awk '{printf "  Disk: %s used of %s (%s available)\n", $3, $2, $4}'

docker_data=$(docker system df --format '{{.Size}}' 2>/dev/null | head -1)
echo -e "  Docker: ${docker_data:-unknown}"

echo ""

# ─── Summary ────────────────────────────────────────────────────
echo "══════════════════════════════════════════"
echo -e "  ${GREEN}${PASS} passed${NC}, ${RED}${FAIL} failed${NC}, ${YELLOW}${WARN} warnings${NC}"
echo "══════════════════════════════════════════"
echo ""

if [ "$FAIL" -eq 0 ]; then
    echo -e "${GREEN}All checks passed.${NC} Next: set up Tailscale Serve for HTTPS."
    echo ""
    read -rp "Run serve.sh now? [Y/n] " confirm
    if [[ "${confirm,,}" != "n" ]]; then
        exec "$(dirname "$0")/serve.sh"
    fi
else
    echo -e "${RED}${FAIL} issue(s) found.${NC} Fix them above, then re-run this script."
    exit 1
fi
