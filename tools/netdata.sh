#!/usr/bin/env bash
G=$'\033[32m'; Y=$'\033[33m'; C=$'\033[36m'; N=$'\033[0m'
clear; echo -e "${C}  📊 SilentXdev — Netdata Monitoring${N}"; echo ""
bash <(curl -fsSL https://my-netdata.io/kickstart.sh) --dont-start-it --stable-channel
systemctl enable --now netdata
IP=$(hostname -I | awk '{print $1}')
echo -e "${G}✔ Netdata running at: ${C}http://${IP}:19999${N}"
echo -e "${Y}Open port: ufw allow 19999${N}"; read -rp "Press [Enter]..." _
