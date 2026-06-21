#!/usr/bin/env bash
# SilentXdev — Install Extension: pterodactylcpuburst
export LC_ALL=C.UTF-8
G=$'\033[1;38;5;82m'; Y=$'\033[1;38;5;220m'; C=$'\033[1;38;5;51m'; R=$'\033[1;38;5;196m'; N=$'\033[0m'
PANEL="/var/www/pterodactyl"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BP_LOCAL="${SCRIPT_DIR}/pterodactylcpuburst.blueprint"
BASE="https://raw.githubusercontent.com/akshadowxff/one-click-cmd/refs/heads/main"
[[ ! -d "$PANEL" ]] && echo -e "${R}✖ Panel not found at $PANEL — install panel first!" && exit 1
[[ ! -f "$PANEL/blueprint.sh" ]] && echo -e "${R}✖ Blueprint not installed!" && exit 1
cd "$PANEL"
if [[ -f "$BP_LOCAL" ]]; then
    echo -e "${C}Installing pterodactylcpuburst (local)..."
    bash blueprint.sh -install "$BP_LOCAL"
else
    echo -e "${Y}Downloading pterodactylcpuburst..."
    curl -fsSL "${BASE}/extensions/pterodactylcpuburst.blueprint" -o /tmp/pterodactylcpuburst.blueprint
    bash blueprint.sh -install /tmp/pterodactylcpuburst.blueprint
    rm -f /tmp/pterodactylcpuburst.blueprint
fi
echo -e "${G}✔ Extension pterodactylcpuburst installed!"
