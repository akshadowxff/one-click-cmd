#!/usr/bin/env bash
G=$'\033[32m'; Y=$'\033[33m'; R=$'\033[31m'; C=$'\033[36m'; W=$'\033[97m'; N=$'\033[0m'
clear; echo -e "${C}  🔒 SilentXdev SSL Expiry Checker${N}"; echo ""
check_domain() {
    local domain="$1"
    local expiry; expiry=$(echo | openssl s_client -servername "$domain" -connect "${domain}:443" 2>/dev/null | openssl x509 -noout -enddate 2>/dev/null | cut -d= -f2)
    [[ -z "$expiry" ]] && echo -e "  ${R}✖ $domain — Could not fetch cert${N}" && return
    local ep today dl
    ep=$(date -d "$expiry" +%s 2>/dev/null || date -j -f "%b %d %T %Y %Z" "$expiry" +%s 2>/dev/null)
    today=$(date +%s); dl=$(( (ep - today) / 86400 ))
    (( dl <= 7 ))  && echo -e "  ${R}⚠ $domain — EXPIRES IN $dl DAYS! ($expiry)${N}" && return
    (( dl <= 30 )) && echo -e "  ${Y}⚠ $domain — $dl days left ($expiry)${N}" && return
    echo -e "  ${G}✔ $domain — OK, $dl days left${N}"
}
if [[ -d "/etc/letsencrypt/live" ]]; then
    for d in /etc/letsencrypt/live/*/; do
        dom=$(basename "$d"); [[ "$dom" == "README" ]] && continue
        check_domain "$dom"
    done
else
    read -rp "  Domain: " d; check_domain "$d"
fi
echo ""; read -rp "Press [Enter]..." _
