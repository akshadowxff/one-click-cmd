#!/usr/bin/env bash
BASE="https://raw.githubusercontent.com/akshadowxff/one-click-cmd/refs/heads/main"
G=$'\033[1;38;5;82m'; Y=$'\033[1;38;5;220m'; C=$'\033[1;38;5;51m'
R=$'\033[1;38;5;196m'; P=$'\033[1;38;5;201m'; N=$'\033[0m'
pause(){ echo ""; read -rp "  Press [Enter]..." _; }

while true; do
    clear
    echo -e "${P}  🦅 WINGS DAEMON MANAGER${N}"; echo ""
    echo -e "  ${Y}1)${N}  Install Wings"
    echo -e "  ${Y}2)${N}  Start Wings"
    echo -e "  ${Y}3)${N}  Stop Wings"
    echo -e "  ${Y}4)${N}  Restart Wings"
    echo -e "  ${Y}5)${N}  Wings Status"
    echo -e "  ${Y}6)${N}  Wings Logs (live)"
    echo -e "  ${Y}7)${N}  Update Wings Binary"
    echo -e "  ${Y}8)${N}  Database Node Setup"
    echo -e "  ${R}0)${N}  ← Back"; echo ""
    read -rp "  ${Y}Select: ${N}" o
    case $o in
        1) bash <(curl -fsSL "${BASE}/wings/install.sh"); pause ;;
        2) systemctl start wings && echo -e "${G}✔ Started!${N}"; pause ;;
        3) systemctl stop wings && echo -e "${G}✔ Stopped!${N}"; pause ;;
        4) systemctl restart wings && echo -e "${G}✔ Restarted!${N}"; pause ;;
        5) systemctl status wings --no-pager; pause ;;
        6) journalctl -u wings -f ;;
        7)
            ARCH=$(uname -m); [[ "$ARCH" == "x86_64" ]] && ARCH="amd64" || ARCH="arm64"
            curl -L -o /usr/local/bin/wings "https://github.com/pterodactyl/wings/releases/latest/download/wings_linux_${ARCH}"
            chmod +x /usr/local/bin/wings && systemctl restart wings
            echo -e "${G}✔ Wings updated!${N}"; pause ;;
        8) bash <(curl -fsSL "${BASE}/wings/db.sh"); pause ;;
        0) exit 0 ;;
        *) echo -e "${R}Invalid${N}"; sleep 1 ;;
    esac
done
