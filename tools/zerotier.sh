#!/usr/bin/env bash
G=$'\033[1;38;5;82m'; Y=$'\033[1;38;5;220m'; C=$'\033[1;38;5;51m'; N=$'\033[0m'
clear; echo -e "${C}  🌐 SilentXdev — ZeroTier${N}"; echo ""
curl -s https://install.zerotier.com | bash
systemctl enable --now zerotier-one
read -rp "${C}Network ID to join: ${N}" NID
[[ -n "$NID" ]] && zerotier-cli join "$NID"
echo -e "${G}✔ ZeroTier ready!${N}"; zerotier-cli status
read -rp "Press [Enter]..." _
