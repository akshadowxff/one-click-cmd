#!/usr/bin/env bash
G=$'\033[1;38;5;82m'; Y=$'\033[1;38;5;220m'; C=$'\033[1;38;5;51m'; N=$'\033[0m'
clear; echo -e "${C}  🧹 SilentXdev Disk Cleanup${N}"; echo ""
echo -e "${Y}Before:${N}"; df -h /; echo ""
apt autoremove -y && apt autoclean -y && apt clean
find /var/log -type f -name "*.log" -mtime +7 -delete 2>/dev/null || true
find /var/log -type f -name "*.gz"  -mtime +7 -delete 2>/dev/null || true
journalctl --vacuum-time=7d 2>/dev/null || true
echo -e "${G}✔ Done!${N}"; echo -e "${Y}After:${N}"; df -h /
read -rp "Press [Enter]..." _
