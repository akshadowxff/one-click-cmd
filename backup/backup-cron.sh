#!/usr/bin/env bash
G=$'\033[1;38;5;82m'; Y=$'\033[1;38;5;220m'; C=$'\033[1;38;5;51m'; N=$'\033[0m'
BASE="https://raw.githubusercontent.com/akshadowxff/one-click-cmd/refs/heads/main"
echo -e "${C}  ⏰ Auto Backup CRON Setup${N}"; echo ""
echo -e "  ${Y}1)${N} Daily at 2 AM   ${Y}2)${N} Every 6 Hours   ${Y}3)${N} Weekly (Sunday)   ${Y}4)${N} Custom"
read -rp "  Select: " o
SCRIPT="bash <(curl -fsSL ${BASE}/backup/backup-panel.sh) && bash <(curl -fsSL ${BASE}/backup/backup-db.sh)"
case $o in
    1) CRON="0 2 * * * $SCRIPT" ;;
    2) CRON="0 */6 * * * $SCRIPT" ;;
    3) CRON="0 2 * * 0 $SCRIPT" ;;
    4) read -rp "  Cron expression: " CR; CRON="$CR $SCRIPT" ;;
    *) echo -e "${R}Invalid${N}"; exit 1 ;;
esac
(crontab -l 2>/dev/null | grep -v "silentxdev/backup"; echo "$CRON") | crontab -
echo -e "${G}✔ Backup CRON set!${N}"; crontab -l | grep backup
read -rp "Press [Enter]..." _
