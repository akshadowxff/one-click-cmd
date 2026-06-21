#!/usr/bin/env bash
G=$'\033[32m'; Y=$'\033[33m'; C=$'\033[36m'; N=$'\033[0m'
clear; echo -e "${C}  🔍 SilentXdev Rootkit Scanner${N}"; echo ""
apt update -y && apt install -y rkhunter
rkhunter --update && rkhunter --check --skip-keypress --report-warnings-only
echo -e "${G}✔ Scan complete!${N}"; read -rp "Press [Enter]..." _
