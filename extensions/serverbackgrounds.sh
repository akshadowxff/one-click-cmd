#!/usr/bin/env bash
# SilentXdev — Install Extension: serverbackgrounds
export LC_ALL=C.UTF-8
G=$'\033[1;38;5;82m'; Y=$'\033[1;38;5;220m'; C=$'\033[1;38;5;51m'; R=$'\033[1;38;5;196m'; N=$'\033[0m'
PANEL="/var/www/pterodactyl"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BP_LOCAL="${SCRIPT_DIR}/serverbackgrounds.blueprint"
BASE="https://raw.githubusercontent.com/akshadowxff/one-click-cmd/refs/heads/main"
[[ ! -d "$PANEL" ]] && echo -e "${R}✖ Panel not found at $PANEL — install panel first!" && exit 1
[[ ! -f "$PANEL/blueprint.sh" ]] && echo -e "${R}✖ Blueprint not installed!" && exit 1
cd "$PANEL"
if [[ -f "$BP_LOCAL" ]]; then
    echo -e "${C}Installing serverbackgrounds (local)..."
    bash blueprint.sh -install "$BP_LOCAL"
else
    echo -e "${Y}Downloading serverbackgrounds..."
    curl -fsSL "${BASE}/extensions/serverbackgrounds.blueprint" -o /tmp/serverbackgrounds.blueprint
    bash blueprint.sh -install /tmp/serverbackgrounds.blueprint
    rm -f /tmp/serverbackgrounds.blueprint
fi
echo -e "${G}✔ Extension serverbackgrounds installed!"
