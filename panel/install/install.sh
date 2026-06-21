#!/usr/bin/env bash
# ====================================================
#   SilentXdev — Pterodactyl Panel Auto-Installer
# ====================================================
export LC_ALL=C.UTF-8
G=$'\033[32m'; Y=$'\033[33m'; C=$'\033[36m'; R=$'\033[31m'; P=$'\033[35m'
W=$'\033[97m'; GR=$'\033[38;5;245m'; N=$'\033[0m'

line(){ echo -e "${GR}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${N}"; }
step(){ echo -e "${C}➜ $1${N}"; }
ok()  { echo -e "${G}✔ $1${N}"; }

type_write() {
    local text="$1" delay=0.01
    for ((i=0; i<${#text}; i++)); do echo -ne "${text:$i:1}"; sleep $delay; done
    echo ""
}

loading_bar() {
    echo -ne "${G}[ SYSTEM ] ${N}"
    for i in {1..20}; do echo -ne "█"; sleep 0.03; done
    echo -e " ${C}ONLINE${N}"
}

clear
echo -e "${P}"
cat << "EOF"
 ███████╗██╗██╗     ███████╗███╗   ██╗████████╗██╗  ██╗██████╗ ███████╗██╗   ██╗
 ╚════██║██║██║     ██╔══╝  ██║╚██╗██║   ██║    ██╔██╗ ██║  ██║██╔══╝  ╚██╗ ██╔╝
 ███████║██║███████╗███████╗██║ ╚████║   ██║   ██╔╝ ██╗██████╔╝███████╗ ╚████╔╝
EOF
echo -e "${N}"
line
type_write "SilentXdev Pterodactyl Panel Installer — Production Ready"
loading_bar; echo ""

while true; do
    line; echo -e "${C}>> Enter your domain:${N}"
    echo -ne "${G} root@silentxdev:~\$ ${N}"; read -r DOMAIN
    DOMAIN=${DOMAIN:-panel.example.com}
    echo ""; echo -e "${C}>> Target: ${W}$DOMAIN${N}"
    read -rp "${Y}Confirm? (y/n): ${N}" CONFIRM
    [[ "$CONFIRM" =~ ^[Yy]$ ]] && break
done

echo ""; line; echo -e "${P}>> Installing...${N}"; sleep 0.5

apt update && apt install -y curl apt-transport-https ca-certificates gnupg unzip git tar sudo lsb-release

OS=$(lsb_release -is | tr '[:upper:]' '[:lower:]')
if [[ "$OS" == "ubuntu" ]]; then
    apt install -y software-properties-common
    LC_ALL=C.UTF-8 add-apt-repository -y ppa:ondrej/php
elif [[ "$OS" == "debian" ]]; then
    curl -fsSL https://packages.sury.org/php/apt.gpg | gpg --dearmor -o /usr/share/keyrings/sury-php.gpg
    echo "deb [signed-by=/usr/share/keyrings/sury-php.gpg] https://packages.sury.org/php/ $(lsb_release -cs) main" | tee /etc/apt/sources.list.d/sury-php.list
fi

curl -fsSL https://packages.redis.io/gpg | gpg --dearmor -o /usr/share/keyrings/redis-archive-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/redis-archive-keyring.gpg] https://packages.redis.io/deb $(lsb_release -cs) main" | tee /etc/apt/sources.list.d/redis.list
apt update

apt install -y php8.3 php8.3-{cli,fpm,common,mysql,mbstring,bcmath,xml,zip,curl,gd,tokenizer,ctype,simplexml,dom} \
    mariadb-server nginx redis-server

curl -sS https://getcomposer.org/installer | php -- --install-dir=/usr/local/bin --filename=composer

mkdir -p /var/www/pterodactyl && cd /var/www/pterodactyl
curl -Lo panel.tar.gz https://github.com/pterodactyl/panel/releases/latest/download/panel.tar.gz
tar -xzvf panel.tar.gz && chmod -R 755 storage/* bootstrap/cache/

DB_NAME=panel; DB_USER=pterodactyl; DB_PASS="silentxdev$(shuf -i 1000-9999 -n 1)"
mariadb -e "CREATE USER IF NOT EXISTS '${DB_USER}'@'127.0.0.1' IDENTIFIED BY '${DB_PASS}';" 2>/dev/null
mariadb -e "CREATE DATABASE IF NOT EXISTS ${DB_NAME};" 2>/dev/null
mariadb -e "GRANT ALL PRIVILEGES ON ${DB_NAME}.* TO '${DB_USER}'@'127.0.0.1' WITH GRANT OPTION;" 2>/dev/null
mariadb -e "FLUSH PRIVILEGES;" 2>/dev/null

cp .env.example .env
sed -i "s|APP_URL=.*|APP_URL=https://${DOMAIN}|g" .env
sed -i "s|DB_DATABASE=.*|DB_DATABASE=${DB_NAME}|g" .env
sed -i "s|DB_USERNAME=.*|DB_USERNAME=${DB_USER}|g" .env
sed -i "s|DB_PASSWORD=.*|DB_PASSWORD=${DB_PASS}|g" .env
grep -q "^APP_ENVIRONMENT_ONLY=" .env || echo "APP_ENVIRONMENT_ONLY=false" >> .env

COMPOSER_ALLOW_SUPERUSER=1 composer install --no-dev --optimize-autoloader
php artisan key:generate --force
php artisan migrate --seed --force
chown -R www-data:www-data /var/www/pterodactyl/*

apt install -y cron && systemctl enable --now cron
(crontab -l 2>/dev/null; echo "* * * * * php /var/www/pterodactyl/artisan schedule:run >> /dev/null 2>&1") | crontab -

mkdir -p /etc/certs/panel && cd /etc/certs/panel
openssl req -new -newkey rsa:4096 -days 3650 -nodes -x509 \
  -subj "/CN=Generic SSL" -keyout privkey.pem -out fullchain.pem 2>/dev/null

cat > /etc/nginx/sites-available/pterodactyl.conf << EOF
server { listen 80; server_name ${DOMAIN}; return 301 https://\$host\$request_uri; }
server {
    listen 443 ssl http2; server_name ${DOMAIN};
    root /var/www/pterodactyl/public; index index.php;
    ssl_certificate /etc/certs/panel/fullchain.pem;
    ssl_certificate_key /etc/certs/panel/privkey.pem;
    client_max_body_size 100m;
    location / { try_files \$uri \$uri/ /index.php?\$query_string; }
    location ~ \.php\$ {
        fastcgi_pass unix:/run/php/php8.3-fpm.sock;
        include fastcgi_params;
        fastcgi_param SCRIPT_FILENAME \$document_root\$fastcgi_script_name;
    }
}
EOF
ln -sf /etc/nginx/sites-available/pterodactyl.conf /etc/nginx/sites-enabled/ || true
nginx -t && systemctl restart nginx

cat > /etc/systemd/system/pteroq.service << 'EOF'
[Unit]
Description=Pterodactyl Queue Worker
After=redis-server.service
[Service]
User=www-data; Group=www-data; Restart=always
ExecStart=/usr/bin/php /var/www/pterodactyl/artisan queue:work --queue=high,standard,low --sleep=3 --tries=3
RestartSec=5s
[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload && systemctl enable --now redis-server && systemctl enable --now pteroq.service

cd /var/www/pterodactyl && sed -i '/^APP_ENVIRONMENT_ONLY=/d' .env && echo "APP_ENVIRONMENT_ONLY=false" >> .env
php artisan p:user:make

echo ""; line
echo -e "${G}🚀 Done! Panel: ${C}https://$DOMAIN${N}"
echo -e "${GR}DB Pass: $DB_PASS  |  Powered by SilentXdev 🔥${N}"; line
