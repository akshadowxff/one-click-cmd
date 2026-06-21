#!/usr/bin/env bash
# ============================================================
#   SilentXdev — PufferPanel Installer
# ============================================================
export LC_ALL=C.UTF-8
G=$'\033[1;38;5;82m'; Y=$'\033[1;38;5;220m'; C=$'\033[1;38;5;51m'
R=$'\033[1;38;5;196m'; P=$'\033[1;38;5;201m'; N=$'\033[0m'
clear
echo -e "${P}  🐡 PufferPanel Installer — SilentXdev${N}"; echo ""
[[ "$EUID" -ne 0 ]] && echo -e "${R}✖ Run as root!${N}" && exit 1

echo -e "${Y}➜ Adding PufferPanel repository...${N}"
curl -fsSL https://packagecloud.io/install/repositories/pufferpanel/pufferpanel/script.deb.sh | bash

echo -e "${Y}➜ Installing PufferPanel...${N}"
apt install -y pufferpanel

echo -e "${Y}➜ Enabling & starting PufferPanel...${N}"
systemctl enable --now pufferpanel

echo -e "${Y}➜ Opening firewall port 8080...${N}"
ufw allow 8080/tcp 2>/dev/null || true

echo ""
echo -e "${G}✔ PufferPanel installed!${N}"
IP=$(hostname -I | awk '{print $1}')
echo -e "${C}  Access at: http://${IP}:8080${N}"
echo -e "${Y}  Run: pufferpanel user add — to create your first user${N}"
echo ""
read -rp "  Create admin user now? (y/n): " yn
[[ "$yn" =~ [Yy] ]] && pufferpanel user add
