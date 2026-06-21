#!/usr/bin/env bash
# SilentXdev — Reviactyl Installer
export LC_ALL=C.UTF-8
G=$'\033[1;38;5;82m'; Y=$'\033[1;38;5;220m'; C=$'\033[1;38;5;51m'; R=$'\033[1;38;5;196m'; N=$'\033[0m'
clear
echo -e "${C}  🦕 Reviactyl Installer — SilentXdev${N}"; echo ""
if [[ ! -d /var/www/pterodactyl ]]; then
    echo -e "${R}✖ Pterodactyl panel must be installed first!${N}"; read -rp "Press [Enter]..." _; exit 1
fi
echo -e "${Y}➜ Installing Blueprint framework (required for Reviactyl)...${N}"
bash <(curl -fsSL "https://raw.githubusercontent.com/akshadowxff/one-click-cmd/refs/heads/main/thame/blueprint.sh")
echo ""
echo -e "${Y}➜ Applying Reviactyl theme...${N}"
cd /var/www/pterodactyl
blueprint -install reviactyl 2>/dev/null || \
    bash <(curl -fsSL "https://raw.githubusercontent.com/akshadowxff/one-click-cmd/refs/heads/main/panel/reviactyl/blueprint.sh")
echo -e "${G}✔ Reviactyl applied!${N}"
