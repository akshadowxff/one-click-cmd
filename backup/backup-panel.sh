#!/usr/bin/env bash
G=$'\033[1;38;5;82m'; Y=$'\033[1;38;5;220m'; C=$'\033[1;38;5;51m'; N=$'\033[0m'
PANEL="/var/www/pterodactyl"
DEST="/var/backups/silentxdev"
DATE=$(date +%Y-%m-%d_%H-%M)
mkdir -p "$DEST"
[[ ! -d "$PANEL" ]] && echo -e "${Y}Panel not found!${N}" && exit 1
echo -e "${C}  💾 Backing up panel files...${N}"
tar -czf "${DEST}/panel_${DATE}.tar.gz" "$PANEL" 2>/dev/null
echo -e "${G}✔ Backup saved: ${DEST}/panel_${DATE}.tar.gz${N}"
ls -lh "${DEST}/"
read -rp "Press [Enter]..." _
