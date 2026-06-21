#!/usr/bin/env bash
G=$'\033[32m'; Y=$'\033[33m'; C=$'\033[36m'; N=$'\033[0m'
clear; echo -e "${C}  🛡️ SilentXdev — CrowdSec${N}"; echo ""
curl -s https://install.crowdsec.net | bash
apt install -y crowdsec-nginx-bouncer 2>/dev/null || true
echo -e "${G}✔ CrowdSec installed!${N}"; echo ""
echo -e "${C}Commands:${N}  cscli decisions list | cscli alerts list | cscli ban add ip X.X.X.X"
