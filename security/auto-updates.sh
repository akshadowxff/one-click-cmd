#!/usr/bin/env bash
G=$'\033[32m'; Y=$'\033[33m'; C=$'\033[36m'; N=$'\033[0m'
clear; echo -e "${C}  🔄 SilentXdev Auto Security Updates${N}"; echo ""
apt update -y && apt install -y unattended-upgrades apt-listchanges
dpkg-reconfigure -plow unattended-upgrades
cat > /etc/apt/apt.conf.d/20auto-upgrades << 'EOF'
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Unattended-Upgrade "1";
APT::Periodic::AutocleanInterval "7";
EOF
echo -e "${G}✔ Auto security updates enabled! Daily patches active.${N}"
read -rp "Press [Enter]..." _
