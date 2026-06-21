#!/usr/bin/env bash
# ============================================================
#   SilentXdev — Convoy VPS Panel Installer
# ============================================================
export LC_ALL=C.UTF-8

G=$'\033[1;38;5;82m'
Y=$'\033[1;38;5;220m'
C=$'\033[1;38;5;51m'
R=$'\033[1;38;5;196m'
P=$'\033[1;38;5;201m'
W=$'\033[1;38;5;255m'
GR=$'\033[0;38;5;244m'
N=$'\033[0m'

clear
echo -e "${P}  🚛 CONVOY VPS PANEL INSTALLER${N}"
echo -e "${GR}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${N}"
echo ""

[[ "$EUID" -ne 0 ]] && echo -e "${R}✖ Run as root!${N}" && exit 1

# Check dependencies
echo -e "${Y}➜ Checking dependencies...${N}"
apt update -y && apt install -y curl wget git unzip docker.io docker-compose

echo -e "${Y}➜ Enabling Docker...${N}"
systemctl enable --now docker

# Install Convoy
echo -e "${Y}➜ Installing Convoy...${N}"
bash <(curl -fsSL https://install.convoyp.com) 2>/dev/null || {
    echo -e "${R}✖ Direct installer not available. Trying manual install...${N}"
    docker pull ghcr.io/usenimbus/convoy:latest && \
    echo -e "${G}✔ Convoy image pulled. Configure via docker-compose.${N}" || \
    echo -e "${R}✖ Failed to pull Convoy. Check https://github.com/usenimbus/convoy for manual setup.${N}"
}

echo ""
echo -e "${G}✔ Done! Access Convoy at: http://$(hostname -I | awk '{print $1}'):3000${N}"
echo -e "${GR}  Docs: https://github.com/usenimbus/convoy${N}"
echo ""
