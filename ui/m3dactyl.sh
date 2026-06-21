#!/usr/bin/env bash
# SilentXdev — Install UI Theme: m3dactyl
export LC_ALL=C.UTF-8
G=$'\033[1;38;5;82m'; Y=$'\033[1;38;5;220m'; C=$'\033[1;38;5;51m'; R=$'\033[1;38;5;196m'; N=$'\033[0m'
PANEL="/var/www/pterodactyl"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BP_LOCAL="${SCRIPT_DIR}/m3dactyl.blueprint"
BASE="https://raw.githubusercontent.com/akshadowxff/one-click-cmd/refs/heads/main"
[[ ! -d "$PANEL" ]] && echo -e "${R}✖ Panel not found!" && exit 1
[[ ! -f "$PANEL/blueprint.sh" ]] && echo -e "${R}✖ Blueprint not installed!" && exit 1
cd "$PANEL"
if [[ -f "$BP_LOCAL" ]]; then
    echo -e "${C}Installing theme m3dactyl (local)..."
    bash blueprint.sh -install "$BP_LOCAL"
else
    echo -e "${Y}Downloading m3dactyl..."
    curl -fsSL "${BASE}/ui/m3dactyl.blueprint" -o /tmp/m3dactyl.blueprint
    bash blueprint.sh -install /tmp/m3dactyl.blueprint
    rm -f /tmp/m3dactyl.blueprint
fi
echo -e "${G}✔ Theme m3dactyl installed!"
