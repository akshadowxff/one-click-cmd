#!/usr/bin/env bash
# SilentXdev — Install UI Theme: ArixTheme
export LC_ALL=C.UTF-8
G=$'\033[1;38;5;82m'; Y=$'\033[1;38;5;220m'; C=$'\033[1;38;5;51m'
R=$'\033[1;38;5;196m'; P=$'\033[1;38;5;201m'; N=$'\033[0m'
PANEL="/var/www/pterodactyl"

[[ "$EUID" -ne 0 ]] && echo -e "${R}✖ Run as root!${N}" && exit 1
[[ ! -d "$PANEL" ]] && echo -e "${R}✖ Pterodactyl panel not found at $PANEL${N}" && exit 1

echo -e "${P}  🎨 Installing Arix Theme v2.07...${N}"
echo ""

# Requires Blueprint
if ! command -v blueprint &>/dev/null; then
    echo -e "${Y}  ⚠ Blueprint not found. Installing Blueprint first...${N}"
    bash <(curl -fsSL "https://raw.githubusercontent.com/akshadowxff/one-click-cmd/refs/heads/main/thame/blueprint.sh")
fi

echo -e "${C}  ➜ Downloading ArixTheme...${N}"
cd "$PANEL"
wget -q "https://github.com/Rix-Innovations/ArixTheme/releases/latest/download/ArixTheme.blueprint" -O ArixTheme.blueprint \
    && blueprint install ArixTheme.blueprint \
    && echo -e "${G}  ✔ ArixTheme installed successfully!${N}" \
    || echo -e "${R}  ✖ Failed. Please install manually from: https://github.com/Rix-Innovations/ArixTheme${N}"

rm -f ArixTheme.blueprint
