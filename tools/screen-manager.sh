#!/usr/bin/env bash
# ============================================================
#   SilentXdev — Screen / tmux Session Manager
# ============================================================
export LC_ALL=C.UTF-8
G=$'\033[1;38;5;82m'; Y=$'\033[1;38;5;220m'; C=$'\033[1;38;5;51m'
R=$'\033[1;38;5;196m'; P=$'\033[1;38;5;201m'; W=$'\033[1;38;5;255m'
DG=$'\033[0;38;5;238m'; N=$'\033[0m'

line()  { echo -e "${DG}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${N}"; }
pause() { read -rp "  ${W}Press [Enter] to continue...${N}" _; }

while true; do
    clear
    echo -e "${P}  🖥️  Screen / tmux Manager — SilentXdev${N}"; line; echo ""

    # Status
    SC_VER=$(screen --version 2>/dev/null | head -1 || echo "not installed")
    TM_VER=$(tmux -V 2>/dev/null || echo "not installed")
    echo -e "  screen: ${C}${SC_VER}${N}"
    echo -e "  tmux:   ${C}${TM_VER}${N}"; echo ""

    # Active sessions
    echo -e "  ${W}Active screen sessions:${N}"
    screen -ls 2>/dev/null | grep -E "^\s+[0-9]+" | while read -r line; do
        echo -e "  ${Y}●${N} $line"
    done || echo -e "  ${DG}(none)${N}"
    echo ""
    echo -e "  ${W}Active tmux sessions:${N}"
    tmux ls 2>/dev/null | while read -r line; do
        echo -e "  ${Y}●${N} $line"
    done || echo -e "  ${DG}(none)${N}"
    echo ""

    line; echo ""
    echo -e "  ${C}── SCREEN ──────────────────────${N}"
    echo -e "  ${Y}1)${N}  New screen session"
    echo -e "  ${Y}2)${N}  Attach to screen session"
    echo -e "  ${Y}3)${N}  Kill a screen session"
    echo -e "  ${Y}4)${N}  Kill ALL screen sessions"
    echo ""
    echo -e "  ${C}── TMUX ────────────────────────${N}"
    echo -e "  ${Y}5)${N}  New tmux session"
    echo -e "  ${Y}6)${N}  Attach to tmux session"
    echo -e "  ${Y}7)${N}  Kill a tmux session"
    echo -e "  ${Y}8)${N}  Kill ALL tmux sessions"
    echo ""
    echo -e "  ${Y}9)${N}  Install screen + tmux"
    echo ""
    echo -e "  ${DG}[0] ← Back${N}"; echo ""
    read -rp "  ❯ " o
    case $o in
        1)
            read -rp "  ❯ Session name: " name
            name="${name:-silentxdev}"
            screen -S "$name" && echo -e "${G}✔ Session '${name}' ended${N}"; pause ;;
        2)
            screen -ls 2>/dev/null
            read -rp "  ❯ Session name/ID: " name
            screen -r "$name"; pause ;;
        3)
            screen -ls 2>/dev/null
            read -rp "  ❯ Session name/ID to kill: " name
            screen -X -S "$name" quit && echo -e "${G}✔ Killed: ${name}${N}"; pause ;;
        4)
            screen -ls 2>/dev/null | grep -E "^\s+[0-9]+" | awk '{print $1}' | while read -r s; do
                screen -X -S "$s" quit 2>/dev/null
            done
            echo -e "${G}✔ All screen sessions killed${N}"; pause ;;
        5)
            read -rp "  ❯ Session name: " name
            name="${name:-silentxdev}"
            tmux new-session -s "$name"; pause ;;
        6)
            tmux ls 2>/dev/null
            read -rp "  ❯ Session name: " name
            tmux attach-session -t "$name"; pause ;;
        7)
            tmux ls 2>/dev/null
            read -rp "  ❯ Session name to kill: " name
            tmux kill-session -t "$name" && echo -e "${G}✔ Killed: ${name}${N}"; pause ;;
        8)
            tmux kill-server 2>/dev/null && echo -e "${G}✔ All tmux sessions killed${N}"; pause ;;
        9)
            apt install -y screen tmux && echo -e "${G}✔ screen + tmux installed!${N}"; pause ;;
        0) break ;;
        *) echo -e "${R}Invalid${N}"; sleep 1 ;;
    esac
done
