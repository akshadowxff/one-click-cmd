#!/usr/bin/env bash
export LC_ALL=C.UTF-8
C=$'\033[36m'; G=$'\033[32m'; R=$'\033[31m'; Y=$'\033[33m'; N=$'\033[0m'
pause(){ printf '\n'; read -rp "  Press [Enter]... " _; }

while true; do
    clear
    echo -e "${R}  ── 🛡️ FAIL2BAN ────────────────────────────────────${N}"; echo ""
    echo -e "  ${C}1)${N} Install Fail2Ban"
    echo -e "  ${C}2)${N} Start / Enable"
    echo -e "  ${C}3)${N} Show Status"
    echo -e "  ${C}4)${N} Show Banned IPs"
    echo -e "  ${C}5)${N} Unban an IP"
    echo -e "  ${C}6)${N} Ban an IP manually"
    echo -e "  ${C}7)${N} Setup SSH Protection"
    echo -e "  ${C}8)${N} Setup Nginx Protection"
    echo -e "  ${R}9)${N} Exit"; echo ""
    read -rp "  ${Y}Select [1-9]: ${N}" opt
    case $opt in
        1) apt update -y && apt install -y fail2ban && systemctl enable --now fail2ban; echo -e "${G}✔ Installed!${N}"; pause ;;
        2) systemctl enable --now fail2ban; pause ;;
        3) fail2ban-client status; pause ;;
        4) for j in $(fail2ban-client status 2>/dev/null | grep "Jail list" | sed 's/.*://;s/,//g'); do
               echo -e "${C}[$j]${N}"; fail2ban-client status "$j" 2>/dev/null | grep "Banned IP"; done; pause ;;
        5) read -rp "${C}Jail: ${N}" j; read -rp "${C}IP: ${N}" ip; fail2ban-client set "$j" unbanip "$ip"; pause ;;
        6) read -rp "${C}Jail: ${N}" j; read -rp "${C}IP: ${N}" ip; fail2ban-client set "$j" banip "$ip"; pause ;;
        7) cat > /etc/fail2ban/jail.d/sshd.conf << 'EOF'
[sshd]
enabled = true; port = ssh; filter = sshd; logpath = /var/log/auth.log; maxretry = 5; bantime = 3600; findtime = 600
EOF
           systemctl restart fail2ban; echo -e "${G}✔ SSH protection configured!${N}"; pause ;;
        8) cat > /etc/fail2ban/jail.d/nginx.conf << 'EOF'
[nginx-http-auth]
enabled = true; port = http,https; logpath = /var/log/nginx/error.log; maxretry = 5; bantime = 3600
EOF
           systemctl restart fail2ban; echo -e "${G}✔ Nginx protection configured!${N}"; pause ;;
        9) exit 0 ;;
        *) echo -e "${R}Invalid${N}"; sleep 1 ;;
    esac
done
