#!/usr/bin/env bash
export LC_ALL=C.UTF-8
C=$'\033[36m'; G=$'\033[32m'; R=$'\033[31m'; Y=$'\033[33m'; W=$'\033[97m'; N=$'\033[0m'
GR=$'\033[38;5;245m'
pause(){ printf '\n'; read -rp "  Press [Enter]... " _; }
command -v ufw &>/dev/null || { apt update -y && apt install -y ufw; }

while true; do
    clear
    echo -e "${R}  ── 🔥 UFW FIREWALL MANAGER ─────────────────────${N}"; echo ""
    echo -e "  ${C}1)${N} Enable Firewall"
    echo -e "  ${C}2)${N} Disable Firewall"
    echo -e "  ${C}3)${N} Show Status / Rules"
    echo -e "  ${C}4)${N} Allow a Port"
    echo -e "  ${C}5)${N} Deny a Port"
    echo -e "  ${C}6)${N} Delete a Rule"
    echo -e "  ${C}7)${N} Allow Common Ports (SSH/HTTP/HTTPS/Panel/Wings)"
    echo -e "  ${C}8)${N} Reset All Rules"
    echo -e "  ${R}9)${N} Exit"; echo ""
    read -rp "  ${Y}Select [1-9]: ${N}" opt
    case $opt in
        1) ufw --force enable;  echo -e "${G}✔ Firewall enabled!${N}"; pause ;;
        2) ufw disable;         echo -e "${Y}⚠ Firewall disabled.${N}"; pause ;;
        3) ufw status verbose;  pause ;;
        4) read -rp "${C}Port: ${N}" p; read -rp "${C}Protocol (tcp/udp) [tcp]: ${N}" pr; pr=${pr:-tcp}; ufw allow "${p}/${pr}"; pause ;;
        5) read -rp "${C}Port: ${N}" p; ufw deny "$p"; pause ;;
        6) ufw status numbered; read -rp "${C}Rule #: ${N}" n; ufw --force delete "$n"; pause ;;
        7) for p in 22/tcp 80/tcp 443/tcp 8080/tcp 2096/tcp 2022/tcp; do ufw allow "$p"; done; ufw --force enable; echo -e "${G}✔ Common ports allowed!${N}"; pause ;;
        8) read -rp "${R}Type 'yes' to reset: ${N}" c; [[ "$c" == "yes" ]] && ufw --force reset; pause ;;
        9) exit 0 ;;
        *) echo -e "${R}Invalid${N}"; sleep 1 ;;
    esac
done
