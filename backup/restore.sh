#!/usr/bin/env bash
G=$'\033[1;38;5;82m'; R=$'\033[1;38;5;196m'; Y=$'\033[1;38;5;220m'; C=$'\033[1;38;5;51m'; N=$'\033[0m'
DEST="/var/backups/silentxdev"
echo -e "${C}  ♻️ SilentXdev Restore${N}"; echo ""
echo -e "${Y}Available backups in ${DEST}:${N}"
ls -lh "$DEST" 2>/dev/null || { echo -e "${R}No backups found!${N}"; exit 1; }
echo ""
read -rp "  Enter filename to restore: " FILE
[[ ! -f "${DEST}/${FILE}" ]] && echo -e "${R}File not found!${N}" && exit 1
if [[ "$FILE" == *.tar.gz ]]; then
    tar -xzf "${DEST}/${FILE}" -C / && echo -e "${G}✔ Files restored!${N}"
elif [[ "$FILE" == *.sql.gz ]]; then
    read -rp "  Database name: " DB
    gunzip -c "${DEST}/${FILE}" | mariadb "$DB" && echo -e "${G}✔ DB restored!${N}"
fi
read -rp "Press [Enter]..." _
