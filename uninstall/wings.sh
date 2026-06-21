#!/usr/bin/env bash
G=$'\033[1;38;5;82m'; R=$'\033[1;38;5;196m'; Y=$'\033[1;38;5;220m'; N=$'\033[0m'
echo -e "${R}  🗑️ Uninstall Wings${N}"; echo ""
read -rp "  Type YES to confirm: " c
[[ "$c" != "YES" ]] && echo "Cancelled." && exit 0
systemctl stop wings 2>/dev/null || true
systemctl disable wings 2>/dev/null || true
rm -f /usr/local/bin/wings
rm -f /etc/systemd/system/wings.service
systemctl daemon-reload
echo -e "${G}✔ Wings removed! (Docker and config kept)${N}"
read -rp "Press [Enter]..." _
