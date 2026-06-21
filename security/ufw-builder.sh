#!/usr/bin/env bash
# ============================================================
#   SilentXdev — UFW Rule Builder
# ============================================================
export LC_ALL=C.UTF-8
G=$'\033[1;38;5;82m'; Y=$'\033[1;38;5;220m'; C=$'\033[1;38;5;51m'
R=$'\033[1;38;5;196m'; P=$'\033[1;38;5;201m'; W=$'\033[1;38;5;255m'
DG=$'\033[0;38;5;238m'; N=$'\033[0m'

line()  { echo -e "${DG}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${N}"; }
pause() { read -rp "  ${W}Press [Enter] to continue...${N}" _; }

[[ "$EUID" -ne 0 ]] && echo -e "${R}✖ Run as root!${N}" && exit 1

# Install UFW if missing
command -v ufw &>/dev/null || apt install -y ufw 2>/dev/null

while true; do
    clear
    echo -e "${P}  🔥 UFW Rule Builder — SilentXdev${N}"; line; echo ""
    UFW_STATUS=$(ufw status | head -1)
    echo -e "  Firewall: ${C}${UFW_STATUS}${N}"; echo ""
    echo -e "  ${Y}1)${N}  Show all rules"
    echo -e "  ${Y}2)${N}  Allow a port"
    echo -e "  ${Y}3)${N}  Deny a port"
    echo -e "  ${Y}4)${N}  Delete a rule"
    echo -e "  ${Y}5)${N}  Allow common ports (SSH 22, HTTP 80, HTTPS 443)"
    echo -e "  ${Y}6)${N}  Allow Pterodactyl ports (80,443,2022,8080)"
    echo -e "  ${Y}7)${N}  Enable UFW"
    echo -e "  ${Y}8)${N}  Disable UFW"
    echo -e "  ${Y}9)${N}  Reset ALL rules ${R}(danger!)${N}"
    echo -e "  ${Y}10)${N} Block an IP address"
    echo -e "  ${Y}11)${N} Unblock an IP address"
    echo ""
    echo -e "  ${DG}[0] ← Back${N}"; echo ""
    read -rp "  ❯ " o
    case $o in
        1) ufw status numbered; pause ;;
        2)
            read -rp "  ❯ Port to allow (e.g. 8080 or 8080/tcp): " PORT
            read -rp "  ❯ Protocol [tcp/udp/both, default=tcp]: " PROTO
            PROTO="${PROTO:-tcp}"
            [[ "$PROTO" == "both" ]] && ufw allow "${PORT}/tcp" && ufw allow "${PORT}/udp" \
                || ufw allow "${PORT}/${PROTO}"
            echo -e "${G}✔ Allowed: ${PORT}${N}"; pause ;;
        3)
            read -rp "  ❯ Port to deny: " PORT
            ufw deny "$PORT"
            echo -e "${G}✔ Denied: ${PORT}${N}"; pause ;;
        4)
            ufw status numbered
            echo ""
            read -rp "  ❯ Rule number to delete: " NUM
            ufw --force delete "$NUM" && echo -e "${G}✔ Deleted rule #${NUM}${N}"; pause ;;
        5)
            ufw allow 22/tcp
            ufw allow 80/tcp
            ufw allow 443/tcp
            echo -e "${G}✔ Allowed SSH, HTTP, HTTPS${N}"; pause ;;
        6)
            for p in 22 80 443 2022 8080; do ufw allow $p/tcp; done
            echo -e "${G}✔ Pterodactyl ports allowed${N}"; pause ;;
        7) ufw --force enable  && echo -e "${G}✔ UFW enabled${N}";  pause ;;
        8) ufw disable         && echo -e "${G}✔ UFW disabled${N}"; pause ;;
        9)
            read -rp "  ${R}RESET all UFW rules? (yes/N): ${N}" c
            [[ "$c" == "yes" ]] && ufw --force reset && echo -e "${G}✔ Reset done${N}" || echo -e "${Y}Cancelled${N}"
            pause ;;
        10)
            read -rp "  ❯ IP to block: " IP
            ufw deny from "$IP" && echo -e "${G}✔ Blocked: ${IP}${N}"; pause ;;
        11)
            read -rp "  ❯ IP to unblock: " IP
            ufw delete deny from "$IP" && echo -e "${G}✔ Unblocked: ${IP}${N}"; pause ;;
        0) break ;;
        *) echo -e "${R}Invalid${N}"; sleep 1 ;;
    esac
done
