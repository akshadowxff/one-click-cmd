#!/usr/bin/env bash
G=$'\033[1;38;5;82m'; Y=$'\033[1;38;5;220m'; C=$'\033[1;38;5;51m'; N=$'\033[0m'
echo -e "${C}  ☁️ SilentXdev Rclone Setup${N}"; echo ""
command -v rclone &>/dev/null || { curl https://rclone.org/install.sh | bash; }
echo -e "${Y}Run: rclone config — to set up your cloud provider${N}"
echo -e "${C}Then: rclone copy /var/backups/silentxdev remote:backups${N}"
read -rp "Open rclone config now? (y/n): " r
[[ "$r" == "y" ]] && rclone config
read -rp "Press [Enter]..." _
