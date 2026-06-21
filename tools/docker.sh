#!/usr/bin/env bash
G=$'\033[1;38;5;82m'; Y=$'\033[1;38;5;220m'; C=$'\033[1;38;5;51m'; N=$'\033[0m'
clear; echo -e "${C}  🐳 SilentXdev — Docker Install${N}"; echo ""
if command -v docker &>/dev/null; then
    echo -e "${G}✔ Docker already installed: $(docker --version)${N}"
else
    echo -e "${Y}Installing Docker...${N}"
    curl -fsSL https://get.docker.com/ | bash
    systemctl enable --now docker
    echo -e "${G}✔ Docker installed!${N}"
fi
echo -e "${C}  Installing Docker Compose...${N}"
curl -SL "https://github.com/docker/compose/releases/latest/download/docker-compose-linux-$(uname -m)" -o /usr/local/bin/docker-compose 2>/dev/null
chmod +x /usr/local/bin/docker-compose
echo -e "${G}✔ Docker Compose ready!${N}"
docker --version; docker compose version 2>/dev/null || docker-compose --version
read -rp "Press [Enter]..." _
