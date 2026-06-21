#!/usr/bin/env bash
G=$'\033[32m'; Y=$'\033[33m'; C=$'\033[36m'; W=$'\033[97m'; N=$'\033[0m'
clear; echo -e "${C}  💡 SilentXdev Swap Creator${N}"; echo ""
free -h; echo ""
swapon --show | grep -q "/swapfile" && { read -rp "${Y}Swap exists. Recreate? (y/n): ${N}" r; [[ "$r" != "y" ]] && exit 0; swapoff /swapfile; }
read -rp "${C}Swap size in GB [2]: ${N}" S; S=${S:-2}
fallocate -l "${S}G" /swapfile || dd if=/dev/zero of=/swapfile bs=1M count=$((S*1024))
chmod 600 /swapfile && mkswap /swapfile && swapon /swapfile
grep -q "/swapfile" /etc/fstab || echo "/swapfile none swap sw 0 0" >> /etc/fstab
sysctl vm.swappiness=10; grep -q vm.swappiness /etc/sysctl.conf && sed -i "s/vm.swappiness=.*/vm.swappiness=10/" /etc/sysctl.conf || echo "vm.swappiness=10" >> /etc/sysctl.conf
echo -e "${G}✔ ${S}GB Swap created!${N}"; free -h; read -rp "Press [Enter]..." _
