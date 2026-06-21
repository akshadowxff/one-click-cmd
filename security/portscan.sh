#!/usr/bin/env bash
G=$'\033[32m'; Y=$'\033[33m'; C=$'\033[36m'; N=$'\033[0m'
clear; echo -e "${C}  🔍 SilentXdev Port Scanner${N}"; echo ""
command -v nmap &>/dev/null || { apt update -y && apt install -y nmap; }
read -rp "${C}Target IP/Domain [127.0.0.1]: ${N}" t; t=${t:-127.0.0.1}
nmap -sV --open "$t"; read -rp "Press [Enter]..." _
