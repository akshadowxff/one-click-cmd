#!/usr/bin/env bash
G=$'\033[1;38;5;82m'; Y=$'\033[1;38;5;220m'; C=$'\033[1;38;5;51m'; N=$'\033[0m'
DEST="/var/backups/silentxdev"
DATE=$(date +%Y-%m-%d_%H-%M)
mkdir -p "$DEST"
echo -e "${C}  🗄️ Backing up databases...${N}"
for DB in panel reviactyl pelican wings_db; do
    mariadb -e "SHOW DATABASES;" 2>/dev/null | grep -q "^${DB}$" || continue
    mysqldump "$DB" > "${DEST}/${DB}_${DATE}.sql" 2>/dev/null && \
        gzip "${DEST}/${DB}_${DATE}.sql" && \
        echo -e "${G}✔ ${DB} → ${DEST}/${DB}_${DATE}.sql.gz${N}"
done
read -rp "Press [Enter]..." _
