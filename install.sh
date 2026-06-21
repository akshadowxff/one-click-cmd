#!/usr/bin/env bash
# ============================================================
#   SilentXdev — One-Click CMD Installer
#   Run: bash <(curl -fsSL https://raw.githubusercontent.com/akshadowxff/one-click-cmd/refs/heads/main/install.sh)
# ============================================================
export LC_ALL=C.UTF-8

P=$'\033[1;38;5;201m'
G=$'\033[1;38;5;82m'
C=$'\033[1;38;5;51m'
Y=$'\033[1;38;5;220m'
R=$'\033[1;38;5;196m'
W=$'\033[1;38;5;255m'
GR=$'\033[0;38;5;244m'
N=$'\033[0m'

REPO="https://raw.githubusercontent.com/akshadowxff/one-click-cmd/refs/heads/main"
CMD_NAME="SilentXdev"
CMD_PATH="/usr/local/bin/${CMD_NAME}"

clear
echo -e "${P}"
cat << 'BANNER'
 ███████╗██╗██╗     ███████╗███╗   ██╗████████╗██╗  ██╗██████╗ ███████╗██╗   ██╗
 ██╔════╝██║██║     ██╔════╝████╗  ██║╚══██╔══╝╚██╗██╔╝██╔══██╗██╔════╝██║   ██║
 ███████╗██║██║     █████╗  ██╔██╗ ██║   ██║    ╚███╔╝ ██║  ██║█████╗  ██║   ██║
 ╚════██║██║██║     ██╔══╝  ██║╚██╗██║   ██║    ██╔██╗ ██║  ██║██╔══╝  ╚██╗ ██╔╝
 ███████║██║███████╗███████╗██║ ╚████║   ██║   ██╔╝ ██╗██████╔╝███████╗ ╚████╔╝ 
 ╚══════╝╚═╝╚══════╝╚══════╝╚═╝  ╚═══╝  ╚═╝   ╚═╝  ╚═╝╚═════╝ ╚══════╝  ╚═══╝  
BANNER
echo -e "${N}"
echo -e "${GR}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${N}"
echo -e "  ${C}github.com/akshadowxff/one-click-cmd${N}"
echo -e "${GR}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${N}"
echo ""

[[ "$EUID" -ne 0 ]] && echo -e "${R}✖ Run as root!${N}" && exit 1

echo -e "${Y}➜ Installing SilentXdev command...${N}"

cat > "${CMD_PATH}" << CMDEOF
#!/usr/bin/env bash
export LC_ALL=C.UTF-8
TMP=\$(mktemp /tmp/silentxdev_menu.XXXXXX.sh)
curl -fsSL "${REPO}/MainMenu" -o "\$TMP" && chmod +x "\$TMP" && bash "\$TMP"
rm -f "\$TMP"
CMDEOF

chmod +x "${CMD_PATH}"

echo -e "${G}✔ Done! Type '${CMD_NAME}' from anywhere to launch.${N}"
echo ""
echo -e "${W}  Launching now...${N}"
echo ""
sleep 1

# Launch the menu
TMP=$(mktemp /tmp/silentxdev_menu.XXXXXX.sh)
curl -fsSL "${REPO}/MainMenu" -o "$TMP" && chmod +x "$TMP" && bash "$TMP"
rm -f "$TMP"
