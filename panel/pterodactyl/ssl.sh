#!/usr/bin/env bash
# ============================================================
#   SilentXdev — Pterodactyl Nginx / SSL Configurator
# ============================================================
export LC_ALL=C.UTF-8

RED='\033[0;31m'; GREEN='\033[0;32m'; CYAN='\033[0;36m'
YELLOW='\033[1;33m'; BOLD='\033[1m'; NC='\033[0m'
PHP_VERSION="${PHP_VERSION:-8.3}"

clear
echo -e "${CYAN}${BOLD}=========================================${NC}"
echo -e "${CYAN}    PTERODACTYL NGINX / SSL CONFIGURATOR  ${NC}"
echo -e "${CYAN}=========================================${NC}"
echo ""
echo -e "${BOLD}Select Configuration Mode:${NC}"
echo -e "  ${GREEN}[1]${NC} SSL / HTTPS  ${YELLOW}(Secure — Let's Encrypt or custom cert)${NC}"
echo -e "  ${RED}[2]${NC}  No SSL / HTTP  ${YELLOW}(Insecure)${NC}"
echo -e "  ${CYAN}[3]${NC} Auto Certbot  ${YELLOW}(Install SSL + Certbot auto-renew)${NC}"
echo ""
read -p "Select option [1-3]: " OPTION

echo ""
read -p "Enter your Domain (e.g., panel.example.com): " DOMAIN

echo ""
echo -e "${YELLOW}[*] Preparing environment...${NC}"
cd /var/www/pterodactyl 2>/dev/null || { echo -e "${RED}[!] Pterodactyl directory not found!${NC}"; exit 1; }
rm -f /etc/nginx/sites-enabled/default
rm -f /etc/nginx/sites-available/pterodactyl.conf

if [ "$OPTION" == "1" ]; then
    # ── SSL / HTTPS ──────────────────────────────────────
    echo -e "${YELLOW}[?] SSL Certificate path:${NC}"
    echo -e "    ${BOLD}y${NC} = Let's Encrypt (/etc/letsencrypt/live/${DOMAIN})"
    echo -e "    ${BOLD}n${NC} = Self-signed (/etc/certs/panel)"
    read -p "Use Let's Encrypt path? (y/n): " SSLTYPE

    if [[ "$SSLTYPE" =~ [Yy] ]]; then
        CERT="/etc/letsencrypt/live/${DOMAIN}/fullchain.pem"
        KEY="/etc/letsencrypt/live/${DOMAIN}/privkey.pem"
    else
        CERT="/etc/certs/panel/fullchain.pem"
        KEY="/etc/certs/panel/privkey.pem"
        mkdir -p /etc/certs/panel
        if [[ ! -f "$CERT" ]]; then
            echo -e "${YELLOW}[*] Generating self-signed cert...${NC}"
            openssl req -new -newkey rsa:4096 -days 3650 -nodes -x509 \
                -subj "/CN=${DOMAIN}" -keyout "$KEY" -out "$CERT" 2>/dev/null
        fi
    fi

    sed -i "s|APP_URL=.*|APP_URL=https://${DOMAIN}|g" .env

    cat > /etc/nginx/sites-available/pterodactyl.conf << EOF
server {
    listen 80;
    server_name ${DOMAIN};
    return 301 https://\$server_name\$request_uri;
}
server {
    listen 443 ssl http2;
    server_name ${DOMAIN};
    root /var/www/pterodactyl/public;
    index index.php;
    ssl_certificate ${CERT};
    ssl_certificate_key ${KEY};
    ssl_session_cache shared:SSL:10m;
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_ciphers "ECDHE-ECDSA-AES128-GCM-SHA256:ECDHE-RSA-AES128-GCM-SHA256";
    ssl_prefer_server_ciphers on;
    client_max_body_size 100m;
    client_body_timeout 120s;
    sendfile off;
    location / {
        try_files \$uri \$uri/ /index.php?\$query_string;
    }
    location ~ \.php\$ {
        fastcgi_split_path_info ^(.+\.php)(/.+)\$;
        fastcgi_pass unix:/run/php/php${PHP_VERSION}-fpm.sock;
        fastcgi_index index.php;
        include fastcgi_params;
        fastcgi_param PHP_VALUE "upload_max_filesize=100M \n post_max_size=100M";
        fastcgi_param SCRIPT_FILENAME \$document_root\$fastcgi_script_name;
    }
    location ~ /\.ht { deny all; }
}
EOF

elif [ "$OPTION" == "2" ]; then
    # ── HTTP / No SSL ─────────────────────────────────────
    sed -i "s|APP_URL=.*|APP_URL=http://${DOMAIN}|g" .env

    cat > /etc/nginx/sites-available/pterodactyl.conf << EOF
server {
    listen 80;
    server_name ${DOMAIN};
    root /var/www/pterodactyl/public;
    index index.php;
    charset utf-8;
    client_max_body_size 100m;
    client_body_timeout 120s;
    sendfile off;
    location / {
        try_files \$uri \$uri/ /index.php?\$query_string;
    }
    location ~ \.php\$ {
        fastcgi_split_path_info ^(.+\.php)(/.+)\$;
        fastcgi_pass unix:/run/php/php${PHP_VERSION}-fpm.sock;
        fastcgi_index index.php;
        include fastcgi_params;
        fastcgi_param PHP_VALUE "upload_max_filesize=100M \n post_max_size=100M";
        fastcgi_param SCRIPT_FILENAME \$document_root\$fastcgi_script_name;
    }
    location ~ /\.ht { deny all; }
}
EOF

elif [ "$OPTION" == "3" ]; then
    # ── Auto Certbot ──────────────────────────────────────
    echo -e "${YELLOW}[*] Installing Certbot...${NC}"
    apt install -y certbot python3-certbot-nginx 2>/dev/null
    read -p "Enter email for SSL notifications: " EMAIL
    EMAIL="${EMAIL:-ssl@silentxdev.local}"
    certbot --nginx -d "$DOMAIN" --email "$EMAIL" --agree-tos --non-interactive --redirect
    sed -i "s|APP_URL=.*|APP_URL=https://${DOMAIN}|g" .env
    echo -e "${GREEN}✔ Certbot SSL installed & auto-renew enabled!${NC}"
    exit 0

else
    echo -e "${RED}[!] Invalid option. Exiting.${NC}"
    exit 1
fi

# ── Finalize Nginx ────────────────────────────────────────
ln -sf /etc/nginx/sites-available/pterodactyl.conf /etc/nginx/sites-enabled/pterodactyl.conf
echo -e "${YELLOW}[*] Testing Nginx config...${NC}"
if nginx -t 2>/dev/null; then
    systemctl restart nginx
    echo ""
    echo -e "${CYAN}=========================================${NC}"
    echo -e "${GREEN}✔ Setup Complete!${NC}"
    echo -e "Panel URL: ${BOLD}http$( [ "$OPTION" == "1" ] && echo "s" )://${DOMAIN}${NC}"
    echo -e "${CYAN}=========================================${NC}"
else
    echo -e "${RED}[!] Nginx config failed. Check errors above.${NC}"
    nginx -t
fi
