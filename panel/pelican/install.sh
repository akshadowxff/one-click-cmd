#!/usr/bin/env bash
# SilentXdev — Pelican Panel Installer (Pterodactyl fork)
export LC_ALL=C.UTF-8
G=$'\033[32m'; Y=$'\033[33m'; C=$'\033[36m'; R=$'\033[31m'; P=$'\033[35m'; N=$'\033[0m'

clear; echo -e "${P}  🦤 SilentXdev — Pelican Panel${N}"; echo ""
read -rp "${C}Enter domain (e.g. panel.example.com): ${N}" DOMAIN
DOMAIN=${DOMAIN:-panel.example.com}

apt update && apt install -y curl apt-transport-https ca-certificates gnupg unzip git tar sudo lsb-release

OS=$(lsb_release -is | tr '[:upper:]' '[:lower:]')
if [[ "$OS" == "ubuntu" ]]; then
    add-apt-repository -y ppa:ondrej/php 2>/dev/null
elif [[ "$OS" == "debian" ]]; then
    curl -fsSL https://packages.sury.org/php/apt.gpg | gpg --dearmor -o /usr/share/keyrings/sury-php.gpg
    echo "deb [signed-by=/usr/share/keyrings/sury-php.gpg] https://packages.sury.org/php/ $(lsb_release -cs) main" > /etc/apt/sources.list.d/sury-php.list
fi
curl -fsSL https://packages.redis.io/gpg | gpg --dearmor -o /usr/share/keyrings/redis-archive-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/redis-archive-keyring.gpg] https://packages.redis.io/deb $(lsb_release -cs) main" > /etc/apt/sources.list.d/redis.list
apt update && apt install -y php8.3 php8.3-{cli,fpm,common,mysql,mbstring,bcmath,xml,zip,curl,gd,tokenizer,ctype} \
    mariadb-server nginx redis-server composer

mkdir -p /var/www/pelican && cd /var/www/pelican
curl -Lo panel.tar.gz https://github.com/pelican-dev/panel/releases/latest/download/panel.tar.gz || \
  { echo -e "${R}Download failed — check https://github.com/pelican-dev/panel/releases${N}"; exit 1; }
tar -xzf panel.tar.gz && chmod -R 755 storage/* bootstrap/cache/

DB_PASS="silentxdev$(shuf -i 1000-9999 -n 1)"
mariadb -e "CREATE USER IF NOT EXISTS 'pelican'@'127.0.0.1' IDENTIFIED BY '${DB_PASS}';" 2>/dev/null
mariadb -e "CREATE DATABASE IF NOT EXISTS pelican;" 2>/dev/null
mariadb -e "GRANT ALL PRIVILEGES ON pelican.* TO 'pelican'@'127.0.0.1' WITH GRANT OPTION;" 2>/dev/null
mariadb -e "FLUSH PRIVILEGES;" 2>/dev/null

cp .env.example .env 2>/dev/null
sed -i "s|APP_URL=.*|APP_URL=https://${DOMAIN}|g" .env
sed -i "s|DB_DATABASE=.*|DB_DATABASE=pelican|g" .env
sed -i "s|DB_USERNAME=.*|DB_USERNAME=pelican|g" .env
sed -i "s|DB_PASSWORD=.*|DB_PASSWORD=${DB_PASS}|g" .env

COMPOSER_ALLOW_SUPERUSER=1 composer install --no-dev --optimize-autoloader
php artisan key:generate --force && php artisan migrate --seed --force
chown -R www-data:www-data /var/www/pelican/*

mkdir -p /etc/certs/pelican && cd /etc/certs/pelican
openssl req -new -newkey rsa:4096 -days 3650 -nodes -x509 -subj "/CN=SSL" -keyout privkey.pem -out fullchain.pem 2>/dev/null

cat > /etc/nginx/sites-available/pelican.conf << EOF
server { listen 80; server_name ${DOMAIN}; return 301 https://\$host\$request_uri; }
server {
    listen 443 ssl http2; server_name ${DOMAIN};
    root /var/www/pelican/public; index index.php;
    ssl_certificate /etc/certs/pelican/fullchain.pem;
    ssl_certificate_key /etc/certs/pelican/privkey.pem;
    location / { try_files \$uri \$uri/ /index.php?\$query_string; }
    location ~ \.php\$ { fastcgi_pass unix:/run/php/php8.3-fpm.sock; include fastcgi_params; fastcgi_param SCRIPT_FILENAME \$document_root\$fastcgi_script_name; }
}
EOF
ln -sf /etc/nginx/sites-available/pelican.conf /etc/nginx/sites-enabled/ || true
nginx -t && systemctl reload nginx

cd /var/www/pelican && php artisan p:user:make
echo -e "${G}✔ Pelican installed at https://$DOMAIN | DB Pass: $DB_PASS${N}"
