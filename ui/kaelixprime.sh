#!/usr/bin/env bash
# SilentXdev — Install UI Theme: kaelixprime
export LC_ALL=C.UTF-8
G=$'\033[1;38;5;82m'; Y=$'\033[1;38;5;220m'; C=$'\033[1;38;5;51m'; R=$'\033[1;38;5;196m'; N=$'\033[0m'
PANEL="/var/www/pterodactyl"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BP_LOCAL="${SCRIPT_DIR}/kaelixprime.blueprint"
BASE="https://raw.githubusercontent.com/akshadowxff/one-click-cmd/refs/heads/main"
[[ ! -d "$PANEL" ]] && echo -e "${R}✖ Panel not found!" && exit 1
[[ ! -f "$PANEL/blueprint.sh" ]] && echo -e "${R}✖ Blueprint not installed!" && exit 1
cd "$PANEL"
if [[ -f "$BP_LOCAL" ]]; then
    echo -e "${C}Installing theme kaelixprime (local)..."
    bash blueprint.sh -install "$BP_LOCAL"
else
    echo -e "${Y}Downloading kaelixprime..."
    curl -fsSL "${BASE}/ui/kaelixprime.blueprint" -o /tmp/kaelixprime.blueprint
    bash blueprint.sh -install /tmp/kaelixprime.blueprint
    rm -f /tmp/kaelixprime.blueprint
fi
echo -e "${G}✔ Theme kaelixprime installed!"
