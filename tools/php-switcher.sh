#!/usr/bin/env bash
# ============================================================
#   SilentXdev — Pterodactyl PHP Version Switcher
# ============================================================
export LC_ALL=C.UTF-8
G=$'\033[1;38;5;82m'; Y=$'\033[1;38;5;220m'; C=$'\033[1;38;5;51m'
R=$'\033[1;38;5;196m'; P=$'\033[1;38;5;201m'; W=$'\033[1;38;5;255m'
DG=$'\033[0;38;5;238m'; N=$'\033[0m'

line() { echo -e "${DG}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${N}"; }

clear
echo -e "${P}  🔄 PHP Version Switcher — Pterodactyl${N}"; line; echo ""

[[ "$EUID" -ne 0 ]] && echo -e "${R}✖ Run as root!${N}" && exit 1
[[ ! -d /var/www/pterodactyl ]] && echo -e "${R}✖ Pterodactyl not found!${N}" && exit 1

# Detect current PHP
CURRENT=$(php -r 'echo PHP_MAJOR_VERSION.".".PHP_MINOR_VERSION;' 2>/dev/null || echo "unknown")
echo -e "  ${W}Current PHP:${N} ${G}${CURRENT}${N}"; echo ""
echo -e "  Select target PHP version:"
echo -e "  ${Y}1)${N} PHP 8.1"
echo -e "  ${Y}2)${N} PHP 8.2"
echo -e "  ${Y}3)${N} PHP 8.3 ${G}(Recommended)${N}"
echo ""
read -rp "  ❯ " opt
case $opt in
    1) NEW="8.1" ;;
    2) NEW="8.2" ;;
    3) NEW="8.3" ;;
    *) echo -e "${R}✖ Invalid${N}"; exit 1 ;;
esac

echo -e "${Y}➜ Adding Ondrej PHP repo...${N}"
apt install -y software-properties-common 2>/dev/null
add-apt-repository -y ppa:ondrej/php 2>/dev/null || true
apt update -y

echo -e "${Y}➜ Installing PHP ${NEW} + extensions...${N}"
apt install -y php${NEW} php${NEW}-cli php${NEW}-fpm php${NEW}-gd php${NEW}-mysql \
    php${NEW}-mbstring php${NEW}-bcmath php${NEW}-xml php${NEW}-curl \
    php${NEW}-zip php${NEW}-intl php${NEW}-tokenizer php${NEW}-readline 2>/dev/null

echo -e "${Y}➜ Setting PHP ${NEW} as default...${N}"
update-alternatives --set php /usr/bin/php${NEW} 2>/dev/null || true

# Update nginx config
OLD_VER=$(grep -oP 'php\K[0-9]+\.[0-9]+(?=-fpm)' /etc/nginx/sites-available/pterodactyl.conf 2>/dev/null | head -1)
if [[ -n "$OLD_VER" && "$OLD_VER" != "$NEW" ]]; then
    sed -i "s/php${OLD_VER}-fpm/php${NEW}-fpm/g" /etc/nginx/sites-available/pterodactyl.conf
    echo -e "${G}✔ Nginx config updated: php${OLD_VER} → php${NEW}${N}"
fi

# Restart services
systemctl restart php${NEW}-fpm 2>/dev/null
systemctl disable php${CURRENT}-fpm 2>/dev/null || true
systemctl stop    php${CURRENT}-fpm 2>/dev/null || true
nginx -t && systemctl restart nginx

# Update panel .env
cd /var/www/pterodactyl
php artisan config:clear 2>/dev/null
php artisan view:clear   2>/dev/null

echo ""
echo -e "${G}✔ PHP switched to ${NEW} successfully!${N}"
php -v | head -1
