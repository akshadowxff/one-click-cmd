#!/usr/bin/env bash
G=$'\033[32m'; Y=$'\033[33m'; C=$'\033[36m'; N=$'\033[0m'
clear; echo -e "${C}  🔒 SilentXdev — SSL Certificate (Let's Encrypt)${N}"; echo ""
apt install -y certbot python3-certbot-nginx 2>/dev/null
read -rp "${C}Domain: ${N}" DOMAIN
read -rp "${C}Email: ${N}" EMAIL
certbot --nginx -d "$DOMAIN" --email "$EMAIL" --agree-tos --no-eff-email --redirect
echo -e "${G}✔ SSL installed for $DOMAIN!${N}"
