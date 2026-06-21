#!/usr/bin/env bash
# ============================================================
#   SilentXdev — Live System Resource Monitor
# ============================================================
export LC_ALL=C.UTF-8
G=$'\033[1;38;5;82m'; Y=$'\033[1;38;5;220m'; C=$'\033[1;38;5;51m'
R=$'\033[1;38;5;196m'; P=$'\033[1;38;5;201m'; W=$'\033[1;38;5;255m'
DG=$'\033[0;38;5;238m'; GR=$'\033[0;38;5;244m'; N=$'\033[0m'

bar() {
    local pct=$1 width=30
    local filled=$(( pct * width / 100 ))
    local empty=$(( width - filled ))
    local color
    (( pct >= 90 )) && color=$R || (( pct >= 70 )) && color=$Y || color=$G
    printf "${color}["
    printf '%0.s█' $(seq 1 $filled 2>/dev/null) 2>/dev/null
    printf '%0.s░' $(seq 1 $empty 2>/dev/null) 2>/dev/null
    printf "]${N} %3d%%" "$pct"
}

clear
echo -e "${P}  📊 Live System Monitor — SilentXdev${N}"
echo -e "${GR}  Press Ctrl+C to exit${N}"
echo ""

while true; do
    tput cup 3 0 2>/dev/null || printf "\033[3;0H"

    # ── CPU ─────────────────────────────────────────────
    CPU_IDLE=$(top -bn1 | grep "Cpu(s)" | awk '{print $8}' | tr -d '%id,' 2>/dev/null || echo "0")
    CPU_IDLE=$(echo "$CPU_IDLE" | sed 's/[^0-9.]//g')
    CPU_USE=$(echo "100 - ${CPU_IDLE:-0}" | bc 2>/dev/null || echo "0")
    CPU_USE=${CPU_USE%.*}; (( CPU_USE > 100 )) && CPU_USE=100; (( CPU_USE < 0 )) && CPU_USE=0
    LOAD=$(uptime | awk -F'load average:' '{print $2}' | xargs 2>/dev/null)
    CORES=$(nproc 2>/dev/null || echo "?")

    # ── RAM ─────────────────────────────────────────────
    RAM_INFO=$(free -m | grep "^Mem:")
    RAM_TOTAL=$(echo $RAM_INFO | awk '{print $2}')
    RAM_USED=$(echo  $RAM_INFO | awk '{print $3}')
    RAM_FREE=$(echo  $RAM_INFO | awk '{print $4}')
    (( RAM_TOTAL > 0 )) && RAM_PCT=$(( RAM_USED * 100 / RAM_TOTAL )) || RAM_PCT=0

    # ── SWAP ─────────────────────────────────────────────
    SWAP_INFO=$(free -m | grep "^Swap:")
    SWAP_TOTAL=$(echo $SWAP_INFO | awk '{print $2}')
    SWAP_USED=$(echo  $SWAP_INFO | awk '{print $3}')
    (( SWAP_TOTAL > 0 )) && SWAP_PCT=$(( SWAP_USED * 100 / SWAP_TOTAL )) || SWAP_PCT=0

    # ── DISK ─────────────────────────────────────────────
    DISK_INFO=$(df -h / | tail -1)
    DISK_TOTAL=$(echo $DISK_INFO | awk '{print $2}')
    DISK_USED=$(echo  $DISK_INFO | awk '{print $3}')
    DISK_FREE=$(echo  $DISK_INFO | awk '{print $4}')
    DISK_PCT=$(echo   $DISK_INFO | awk '{print $5}' | tr -d '%')

    # ── NETWORK ──────────────────────────────────────────
    NET_IF=$(ip route get 8.8.8.8 2>/dev/null | awk '{print $5; exit}' || echo "eth0")
    RX1=$(cat /sys/class/net/${NET_IF}/statistics/rx_bytes 2>/dev/null || echo 0)
    TX1=$(cat /sys/class/net/${NET_IF}/statistics/tx_bytes 2>/dev/null || echo 0)
    sleep 1
    RX2=$(cat /sys/class/net/${NET_IF}/statistics/rx_bytes 2>/dev/null || echo 0)
    TX2=$(cat /sys/class/net/${NET_IF}/statistics/tx_bytes 2>/dev/null || echo 0)
    RX_KB=$(( (RX2 - RX1) / 1024 ))
    TX_KB=$(( (TX2 - TX1) / 1024 ))

    # ── SERVICES ─────────────────────────────────────────
    svc_dot() { systemctl is-active --quiet "$1" 2>/dev/null && echo "${G}●${N}" || echo "${R}●${N}"; }

    # ── DRAW ─────────────────────────────────────────────
    echo -e "${DG}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${N}"
    printf "  ${C}CPU ${N}(${CORES} cores)  $(bar $CPU_USE)   ${GR}load: ${LOAD}${N}\n"
    printf "  ${C}RAM ${N}${RAM_USED}M/${RAM_TOTAL}M   $(bar $RAM_PCT)   ${GR}free: ${RAM_FREE}M${N}\n"
    printf "  ${C}SWP ${N}${SWAP_USED}M/${SWAP_TOTAL}M   $(bar $SWAP_PCT)\n"
    printf "  ${C}DSK ${N}${DISK_USED}/${DISK_TOTAL}      $(bar $DISK_PCT)   ${GR}free: ${DISK_FREE}${N}\n"
    echo -e "${DG}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${N}"
    printf "  ${C}NET ${N}${NET_IF}  ${G}▼${N} ${RX_KB} KB/s   ${Y}▲${N} ${TX_KB} KB/s\n"
    echo -e "${DG}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${N}"
    printf "  nginx:$(svc_dot nginx)  mariadb:$(svc_dot mariadb)  wings:$(svc_dot wings)  redis:$(svc_dot redis-server)  pteroq:$(svc_dot pteroq)\n"
    echo -e "${DG}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${N}"
    printf "  ${GR}Uptime: $(uptime -p 2>/dev/null || uptime | awk -F'up' '{print $2}' | awk -F',' '{print $1}')   $(date '+%Y-%m-%d %H:%M:%S')${N}\n"
    echo ""
done
