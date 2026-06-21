#!/usr/bin/env bash
# ============================================================
#   SilentXdev — Nginx Manager
# ============================================================
export LC_ALL=C.UTF-8
G=$'\033[1;38;5;82m'; Y=$'\033[1;38;5;220m'; C=$'\033[1;38;5;51m'
R=$'\033[1;38;5;196m'; P=$'\033[1;38;5;201m'; W=$'\033[1;38;5;255m'
DG=$'\033[0;38;5;238m'; N=$'\033[0m'

line() { echo -e "${DG}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${N}"; }
pause() { read -rp "  ${W}Press [Enter] to return...${N}" _; }

while true; do
    clear
    echo -e "${P}  🌐 Nginx Manager — SilentXdev${N}"; line; echo ""
    STATUS=$(systemctl is-active nginx 2>/dev/null || echo "inactive")
    [[ "$STATUS" == "active" ]] && DOT="${G}●${N}" || DOT="${R}●${N}"
    echo -e "  Nginx status: ${DOT} ${W}${STATUS}${N}"; echo ""
    echo -e "  ${Y}1)${N}  Start Nginx"
    echo -e "  ${Y}2)${N}  Stop Nginx"
    echo -e "  ${Y}3)${N}  Restart Nginx"
    echo -e "  ${Y}4)${N}  Reload (no downtime)"
    echo -e "  ${Y}5)${N}  Test config (nginx -t)"
    echo -e "  ${Y}6)${N}  View error log (last 50 lines)"
    echo -e "  ${Y}7)${N}  Tail error log (live)"
    echo -e "  ${Y}8)${N}  View access log (last 50 lines)"
    echo -e "  ${Y}9)${N}  List enabled sites"
    echo -e "  ${Y}10)${N} Show Nginx version + build info"
    echo -e "  ${Y}11)${N} View Pterodactyl nginx config"
    echo ""
    echo -e "  ${DG}[0] ← Back${N}"; echo ""
    read -rp "  ❯ " o
    case $o in
        1) systemctl start nginx   && echo -e "${G}✔ Started${N}"  || echo -e "${R}✖ Failed${N}"; pause ;;
        2) systemctl stop nginx    && echo -e "${G}✔ Stopped${N}"  || echo -e "${R}✖ Failed${N}"; pause ;;
        3) systemctl restart nginx && echo -e "${G}✔ Restarted${N}" || echo -e "${R}✖ Failed${N}"; pause ;;
        4) systemctl reload nginx  && echo -e "${G}✔ Reloaded${N}" || echo -e "${R}✖ Failed${N}"; pause ;;
        5) nginx -t; pause ;;
        6) tail -n 50 /var/log/nginx/error.log 2>/dev/null || echo "Log not found"; pause ;;
        7) tail -f /var/log/nginx/error.log 2>/dev/null || echo "Log not found"; pause ;;
        8) tail -n 50 /var/log/nginx/access.log 2>/dev/null || echo "Log not found"; pause ;;
        9) ls /etc/nginx/sites-enabled/ 2>/dev/null; pause ;;
        10) nginx -V 2>&1; pause ;;
        11) cat /etc/nginx/sites-available/pterodactyl.conf 2>/dev/null || echo "Config not found"; pause ;;
        0) break ;;
        *) echo -e "${R}Invalid${N}"; sleep 1 ;;
    esac
done
