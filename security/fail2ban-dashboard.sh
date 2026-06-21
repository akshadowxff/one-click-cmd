#!/usr/bin/env bash
# ============================================================
#   SilentXdev — Fail2Ban Status Dashboard
# ============================================================
export LC_ALL=C.UTF-8
G=$'\033[1;38;5;82m'; Y=$'\033[1;38;5;220m'; C=$'\033[1;38;5;51m'
R=$'\033[1;38;5;196m'; P=$'\033[1;38;5;201m'; W=$'\033[1;38;5;255m'
DG=$'\033[0;38;5;238m'; N=$'\033[0m'

line()  { echo -e "${DG}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${N}"; }
pause() { read -rp "  ${W}Press [Enter] to continue...${N}" _; }

[[ "$EUID" -ne 0 ]] && echo -e "${R}✖ Run as root!${N}" && exit 1

if ! command -v fail2ban-client &>/dev/null; then
    echo -e "${R}✖ Fail2Ban not installed!${N}"
    read -rp "  Install now? (y/n): " yn
    [[ "$yn" =~ [Yy] ]] && apt install -y fail2ban && systemctl enable --now fail2ban || exit 1
fi

show_dashboard() {
    clear
    echo -e "${P}  🛡️  Fail2Ban Dashboard — SilentXdev${N}"; line; echo ""
    STATUS=$(systemctl is-active fail2ban 2>/dev/null)
    [[ "$STATUS" == "active" ]] && DOT="${G}●${N}" || DOT="${R}●${N}"
    echo -e "  Service: ${DOT} ${W}${STATUS}${N}"; echo ""
    echo -e "  ${C}Active Jails:${N}"
    fail2ban-client status 2>/dev/null | grep "Jail list" | sed 's/.*Jail list:\s*//' | tr ',' '\n' | while read -r jail; do
        jail=$(echo "$jail" | xargs)
        [[ -z "$jail" ]] && continue
        BANNED=$(fail2ban-client status "$jail" 2>/dev/null | grep "Banned IP" | awk '{print $NF}')
        TOTAL=$(fail2ban-client status "$jail" 2>/dev/null | grep "Total banned" | awk '{print $NF}')
        printf "    ${Y}%-20s${N} banned now: ${R}%-5s${N} total: ${W}%s${N}\n" "$jail" "$BANNED" "$TOTAL"
    done
    echo ""
}

while true; do
    show_dashboard
    line; echo ""
    echo -e "  ${Y}1)${N}  Show banned IPs (all jails)"
    echo -e "  ${Y}2)${N}  Show banned IPs (specific jail)"
    echo -e "  ${Y}3)${N}  Unban an IP"
    echo -e "  ${Y}4)${N}  Ban an IP manually"
    echo -e "  ${Y}5)${N}  Restart Fail2Ban"
    echo -e "  ${Y}6)${N}  View Fail2Ban log (last 50 lines)"
    echo -e "  ${Y}7)${N}  Test jail (check if IP would be banned)"
    echo -e "  ${Y}8)${N}  Reload configuration"
    echo ""
    echo -e "  ${DG}[0] ← Back${N}"; echo ""
    read -rp "  ❯ " o
    case $o in
        1)
            fail2ban-client status 2>/dev/null | grep "Jail list" | sed 's/.*Jail list:\s*//' | tr ',' '\n' | while read -r jail; do
                jail=$(echo "$jail" | xargs); [[ -z "$jail" ]] && continue
                echo -e "\n  ${C}Jail: ${W}${jail}${N}"
                fail2ban-client status "$jail" 2>/dev/null | grep -A1 "Banned IP"
            done; pause ;;
        2)
            fail2ban-client status 2>/dev/null | grep "Jail list"
            read -rp "  ❯ Jail name: " jail
            fail2ban-client status "$jail" 2>/dev/null; pause ;;
        3)
            fail2ban-client status 2>/dev/null | grep "Jail list"
            read -rp "  ❯ Jail name: " jail
            read -rp "  ❯ IP to unban: " ip
            fail2ban-client set "$jail" unbanip "$ip" && echo -e "${G}✔ Unbanned: ${ip}${N}" || echo -e "${R}Failed${N}"
            pause ;;
        4)
            fail2ban-client status 2>/dev/null | grep "Jail list"
            read -rp "  ❯ Jail name: " jail
            read -rp "  ❯ IP to ban: " ip
            fail2ban-client set "$jail" banip "$ip" && echo -e "${G}✔ Banned: ${ip}${N}" || echo -e "${R}Failed${N}"
            pause ;;
        5) systemctl restart fail2ban && echo -e "${G}✔ Restarted${N}"; pause ;;
        6) tail -n 50 /var/log/fail2ban.log 2>/dev/null || journalctl -u fail2ban -n 50 --no-pager; pause ;;
        7)
            read -rp "  ❯ Jail name: " jail
            read -rp "  ❯ IP to test: " ip
            fail2ban-client get "$jail" banip "$ip" 2>/dev/null || echo "Not banned"; pause ;;
        8) fail2ban-client reload && echo -e "${G}✔ Config reloaded${N}"; pause ;;
        0) break ;;
        *) echo -e "${R}Invalid${N}"; sleep 1 ;;
    esac
done
