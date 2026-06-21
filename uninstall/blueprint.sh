#!/usr/bin/env bash
G=$'\033[1;38;5;82m'; R=$'\033[1;38;5;196m'; Y=$'\033[1;38;5;220m'; N=$'\033[0m'
echo -e "${R}  🗑️ Remove Blueprint + Extensions${N}"; echo ""
read -rp "  Type YES to confirm: " c
[[ "$c" != "YES" ]] && echo "Cancelled." && exit 0
path=$(which blueprint 2>/dev/null)
[[ -n "$path" ]] && rm -f "$path"
echo -e "${G}✔ Blueprint removed.${N}"
read -rp "Press [Enter]..." _
