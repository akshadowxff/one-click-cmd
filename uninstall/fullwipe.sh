#!/usr/bin/env bash
R=$'\033[1;38;5;196m'; G=$'\033[1;38;5;82m'; Y=$'\033[1;38;5;220m'; C=$'\033[1;38;5;51m'; N=$'\033[0m'
echo -e "${R}  ⚠️  FULL WIPE — Panel + Wings + Database${N}"
echo -e "${Y}  This will delete EVERYTHING. There is no undo.${N}"; echo ""
read -rp "  Type FULLWIPE to confirm: " c
[[ "$c" != "FULLWIPE" ]] && echo "Cancelled." && exit 0
BASE="https://raw.githubusercontent.com/akshadowxff/one-click-cmd/refs/heads/main"
bash <(curl -fsSL "${BASE}/uninstall/pterodactyl.sh") 2>/dev/null || true
bash <(curl -fsSL "${BASE}/uninstall/wings.sh") 2>/dev/null || true
echo -e "${G}✔ Full wipe done.${N}"
read -rp "Press [Enter]..." _
