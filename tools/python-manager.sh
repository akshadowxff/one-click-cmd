#!/usr/bin/env bash
# ============================================================
#   SilentXdev — Python3 + pip Manager
# ============================================================
export LC_ALL=C.UTF-8
G=$'\033[1;38;5;82m'; Y=$'\033[1;38;5;220m'; C=$'\033[1;38;5;51m'
R=$'\033[1;38;5;196m'; P=$'\033[1;38;5;201m'; W=$'\033[1;38;5;255m'
DG=$'\033[0;38;5;238m'; N=$'\033[0m'

line()  { echo -e "${DG}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${N}"; }
pause() { read -rp "  ${W}Press [Enter] to continue...${N}" _; }

while true; do
    clear
    echo -e "${P}  🐍 Python3 + pip Manager — SilentXdev${N}"; line; echo ""
    PY_VER=$(python3 --version 2>/dev/null || echo "Not installed")
    PIP_VER=$(pip3 --version 2>/dev/null | awk '{print $1" "$2}' || echo "Not installed")
    echo -e "  Python3: ${G}${PY_VER}${N}"
    echo -e "  pip3:    ${G}${PIP_VER}${N}"; echo ""
    echo -e "  ${Y}1)${N}  Install Python3 + pip3"
    echo -e "  ${Y}2)${N}  Install Python3 specific version"
    echo -e "  ${Y}3)${N}  Upgrade pip3"
    echo -e "  ${Y}4)${N}  Install a package"
    echo -e "  ${Y}5)${N}  Uninstall a package"
    echo -e "  ${Y}6)${N}  List installed packages"
    echo -e "  ${Y}7)${N}  Install virtualenv"
    echo -e "  ${Y}8)${N}  Create a virtualenv"
    echo -e "  ${Y}9)${N}  Install requirements.txt"
    echo ""
    echo -e "  ${DG}[0] ← Back${N}"; echo ""
    read -rp "  ❯ " o
    case $o in
        1)
            apt install -y python3 python3-pip python3-venv
            echo -e "${G}✔ Python3 $(python3 --version) + pip3 installed!${N}"; pause ;;
        2)
            echo -e "  ${C}Available versions: 3.9 3.10 3.11 3.12${N}"
            read -rp "  ❯ Version (e.g. 3.11): " v
            add-apt-repository -y ppa:deadsnakes/ppa 2>/dev/null || true
            apt update -y
            apt install -y python${v} python${v}-pip python${v}-venv 2>/dev/null
            echo -e "${G}✔ Python ${v} installed!${N}"; pause ;;
        3)
            pip3 install --upgrade pip
            echo -e "${G}✔ pip3 upgraded!${N}"; pause ;;
        4)
            read -rp "  ❯ Package name: " pkg
            pip3 install "$pkg" && echo -e "${G}✔ Installed: ${pkg}${N}"; pause ;;
        5)
            read -rp "  ❯ Package name: " pkg
            pip3 uninstall -y "$pkg" && echo -e "${G}✔ Removed: ${pkg}${N}"; pause ;;
        6) pip3 list 2>/dev/null; pause ;;
        7)
            pip3 install virtualenv
            echo -e "${G}✔ virtualenv installed!${N}"; pause ;;
        8)
            read -rp "  ❯ Virtualenv path (e.g. ./venv): " vpath
            python3 -m venv "${vpath:-./venv}"
            echo -e "${G}✔ Created: ${vpath:-./venv}${N}"
            echo -e "  Activate: ${C}source ${vpath:-./venv}/bin/activate${N}"; pause ;;
        9)
            read -rp "  ❯ Path to requirements.txt: " req
            pip3 install -r "${req:-requirements.txt}" && echo -e "${G}✔ Requirements installed!${N}"; pause ;;
        0) break ;;
        *) echo -e "${R}Invalid${N}"; sleep 1 ;;
    esac
done
