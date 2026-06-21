#!/usr/bin/env bash
# ============================================================
#   SilentXdev — Cron Job Manager
# ============================================================
export LC_ALL=C.UTF-8
G=$'\033[1;38;5;82m'; Y=$'\033[1;38;5;220m'; C=$'\033[1;38;5;51m'
R=$'\033[1;38;5;196m'; P=$'\033[1;38;5;201m'; W=$'\033[1;38;5;255m'
DG=$'\033[0;38;5;238m'; N=$'\033[0m'

line()  { echo -e "${DG}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${N}"; }
pause() { read -rp "  ${W}Press [Enter] to continue...${N}" _; }

CRON_USER="${SUDO_USER:-root}"

list_jobs() {
    echo ""
    echo -e "  ${C}Current cron jobs for ${W}${CRON_USER}${N}:"
    line
    crontab -u "$CRON_USER" -l 2>/dev/null | grep -v "^#" | grep -v "^$" | nl -ba | while read -r n line; do
        echo -e "  ${Y}${n})${N} ${W}${line}${N}"
    done || echo -e "  ${DG}(no jobs)${N}"
    line
}

add_job() {
    echo ""
    echo -e "  ${C}Quick schedule templates:${N}"
    echo -e "  ${Y}1)${N}  Every minute          → * * * * *"
    echo -e "  ${Y}2)${N}  Every 5 minutes       → */5 * * * *"
    echo -e "  ${Y}3)${N}  Every hour            → 0 * * * *"
    echo -e "  ${Y}4)${N}  Every day at midnight → 0 0 * * *"
    echo -e "  ${Y}5)${N}  Every Sunday at 2am   → 0 2 * * 0"
    echo -e "  ${Y}6)${N}  Custom (type manually)"
    echo ""
    read -rp "  ❯ Schedule template [1-6]: " t
    case $t in
        1) SCHEDULE="* * * * *" ;;
        2) SCHEDULE="*/5 * * * *" ;;
        3) SCHEDULE="0 * * * *" ;;
        4) SCHEDULE="0 0 * * *" ;;
        5) SCHEDULE="0 2 * * 0" ;;
        6) read -rp "  ❯ Enter cron schedule (e.g. */10 * * * *): " SCHEDULE ;;
        *) echo -e "${R}Invalid${N}"; return ;;
    esac
    read -rp "  ❯ Command to run: " CMD
    [[ -z "$CMD" ]] && echo -e "${R}No command entered${N}" && return
    (crontab -u "$CRON_USER" -l 2>/dev/null; echo "$SCHEDULE $CMD") | crontab -u "$CRON_USER" -
    echo -e "${G}✔ Job added: ${SCHEDULE} ${CMD}${N}"
}

delete_job() {
    list_jobs
    echo ""
    read -rp "  ❯ Enter line number to delete: " num
    [[ ! "$num" =~ ^[0-9]+$ ]] && echo -e "${R}Invalid${N}" && return
    JOBS=$(crontab -u "$CRON_USER" -l 2>/dev/null | grep -v "^#" | grep -v "^$")
    NEW=$(echo "$JOBS" | sed "${num}d")
    echo "$NEW" | crontab -u "$CRON_USER" -
    echo -e "${G}✔ Job #${num} deleted${N}"
}

while true; do
    clear
    echo -e "${P}  ⏰ Cron Job Manager — SilentXdev${N}"; line; echo ""
    echo -e "  ${Y}1)${N}  List all cron jobs"
    echo -e "  ${Y}2)${N}  Add new cron job"
    echo -e "  ${Y}3)${N}  Delete a cron job"
    echo -e "  ${Y}4)${N}  Edit crontab manually (nano)"
    echo -e "  ${Y}5)${N}  View cron logs"
    echo -e "  ${Y}6)${N}  Clear ALL cron jobs ${R}(danger!)${N}"
    echo ""
    echo -e "  ${DG}[0] ← Back${N}"; echo ""
    read -rp "  ❯ " o
    case $o in
        1) list_jobs; pause ;;
        2) add_job;   pause ;;
        3) delete_job; pause ;;
        4) crontab -u "$CRON_USER" -e ;;
        5) grep CRON /var/log/syslog 2>/dev/null | tail -30 || \
           journalctl -u cron --no-pager | tail -30; pause ;;
        6)
            read -rp "  ${R}DELETE ALL cron jobs? (yes/N): ${N}" c
            [[ "$c" == "yes" ]] && crontab -u "$CRON_USER" -r && echo -e "${G}✔ Cleared${N}" || echo -e "${Y}Cancelled${N}"
            pause ;;
        0) break ;;
        *) echo -e "${R}Invalid${N}"; sleep 1 ;;
    esac
done
