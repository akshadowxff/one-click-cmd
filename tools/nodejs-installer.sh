#!/usr/bin/env bash
# ============================================================
#   SilentXdev — Node.js Installer (via NVM)
# ============================================================
export LC_ALL=C.UTF-8
G=$'\033[1;38;5;82m'; Y=$'\033[1;38;5;220m'; C=$'\033[1;38;5;51m'
R=$'\033[1;38;5;196m'; P=$'\033[1;38;5;201m'; W=$'\033[1;38;5;255w'
DG=$'\033[0;38;5;238m'; N=$'\033[0m'

line()  { echo -e "${DG}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${N}"; }
pause() { read -rp "  ${W}Press [Enter] to continue...${N}" _; }

W=$'\033[1;38;5;255m'

clear
echo -e "${P}  📦 Node.js Installer — SilentXdev${N}"; line; echo ""

# Show current state
if command -v node &>/dev/null; then
    echo -e "  Current Node: ${G}$(node -v)${N}  npm: ${G}$(npm -v)${N}"; echo ""
fi

echo -e "  ${Y}Install method:${N}"
echo -e "  ${Y}1)${N}  Install via NVM (recommended — manage multiple versions)"
echo -e "  ${Y}2)${N}  Install via NodeSource repo (system-wide)"
echo -e "  ${Y}3)${N}  Manage NVM versions (list/use/remove)"
echo -e "  ${Y}4)${N}  Remove Node.js"
echo ""
echo -e "  ${DG}[0] ← Back${N}"; echo ""
read -rp "  ❯ " o

case $o in
    1)
        echo ""
        echo -e "  ${C}Select Node.js version:${N}"
        echo -e "  ${Y}1)${N}  Node 18 LTS"
        echo -e "  ${Y}2)${N}  Node 20 LTS ${G}(Recommended)${N}"
        echo -e "  ${Y}3)${N}  Node 22 LTS"
        echo -e "  ${Y}4)${N}  Latest (current)"
        read -rp "  ❯ " nv
        case $nv in
            1) NODE_VER="18" ;;
            2) NODE_VER="20" ;;
            3) NODE_VER="22" ;;
            4) NODE_VER="node" ;;
            *) echo -e "${R}Invalid${N}"; exit 1 ;;
        esac
        NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
        echo -e "${Y}➜ Installing NVM...${N}"
        curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash
        export NVM_DIR="$HOME/.nvm"
        # shellcheck source=/dev/null
        [[ -s "$NVM_DIR/nvm.sh" ]] && source "$NVM_DIR/nvm.sh"
        echo -e "${Y}➜ Installing Node ${NODE_VER}...${N}"
        nvm install "$NODE_VER"
        nvm use "$NODE_VER"
        nvm alias default "$NODE_VER"
        echo ""
        echo -e "${G}✔ Node $(node -v) installed via NVM!${N}"
        echo -e "${C}  Add to your shell profile:${N}"
        echo -e '  export NVM_DIR="$HOME/.nvm"'
        echo -e '  [ -s "$NVM_DIR/nvm.sh" ] && source "$NVM_DIR/nvm.sh"'
        ;;
    2)
        echo -e "  ${C}NodeSource version:${N}"
        echo -e "  ${Y}1)${N} Node 18  ${Y}2)${N} Node 20  ${Y}3)${N} Node 22"
        read -rp "  ❯ " nv
        case $nv in 1) V=18 ;; 2) V=20 ;; 3) V=22 ;; *) V=20 ;; esac
        curl -fsSL "https://deb.nodesource.com/setup_${V}.x" | bash -
        apt install -y nodejs
        echo -e "${G}✔ Node $(node -v) + npm $(npm -v) installed!${N}"
        ;;
    3)
        NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
        [[ -s "$NVM_DIR/nvm.sh" ]] && source "$NVM_DIR/nvm.sh" || { echo -e "${R}NVM not installed!${N}"; pause; exit 0; }
        echo -e "  ${C}NVM Version Manager:${N}"
        echo -e "  ${Y}1)${N} List installed versions   ${Y}2)${N} List available LTS"
        echo -e "  ${Y}3)${N} Switch version            ${Y}4)${N} Remove a version"
        read -rp "  ❯ " mv
        case $mv in
            1) nvm ls ;;
            2) nvm ls-remote --lts | tail -20 ;;
            3) read -rp "  ❯ Version to use (e.g. 20): " v; nvm use "$v" ;;
            4) read -rp "  ❯ Version to remove (e.g. 18): " v; nvm uninstall "$v" ;;
        esac
        ;;
    4)
        apt remove -y nodejs npm 2>/dev/null || true
        rm -rf "$HOME/.nvm" 2>/dev/null || true
        echo -e "${G}✔ Node.js removed${N}"
        ;;
    0) exit 0 ;;
esac
echo ""
pause
