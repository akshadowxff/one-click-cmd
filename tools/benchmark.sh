#!/usr/bin/env bash
# ============================================================
#   SilentXdev — VPS Benchmark (CPU + Disk + Network)
# ============================================================
export LC_ALL=C.UTF-8
G=$'\033[1;38;5;82m'; Y=$'\033[1;38;5;220m'; C=$'\033[1;38;5;51m'
R=$'\033[1;38;5;196m'; P=$'\033[1;38;5;201m'; W=$'\033[1;38;5;255m'
DG=$'\033[0;38;5;238m'; GR=$'\033[0;38;5;244m'; N=$'\033[0m'

line()  { echo -e "${DG}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${N}"; }
pause() { read -rp "  ${W}Press [Enter] to continue...${N}" _; }

clear
echo -e "${P}  ⚡ VPS Benchmark — SilentXdev${N}"; line; echo ""
echo -e "  ${GR}This will run CPU, disk and network tests. May take 1-2 min.${N}"; echo ""

# ── SYSTEM INFO ──────────────────────────────────────────────
echo -e "  ${C}System Info${N}"; line
echo -e "  OS:       $(grep PRETTY_NAME /etc/os-release 2>/dev/null | cut -d'"' -f2)"
echo -e "  Kernel:   $(uname -r)"
echo -e "  CPU:      $(grep 'model name' /proc/cpuinfo 2>/dev/null | head -1 | cut -d: -f2 | xargs)"
echo -e "  Cores:    $(nproc)"
echo -e "  RAM:      $(free -h | grep Mem | awk '{print $2}')"
echo -e "  Disk:     $(df -h / | tail -1 | awk '{print $2" total, "$4" free"}')"
echo -e "  IP:       $(curl -s --max-time 3 ifconfig.me 2>/dev/null || hostname -I | awk '{print $1}')"
echo ""

# ── CPU BENCHMARK ────────────────────────────────────────────
echo -e "  ${C}CPU Benchmark (single-core)${N}"; line
echo -ne "  Running... "
START=$(date +%s%N)
dd if=/dev/urandom bs=1M count=256 2>/dev/null | md5sum > /dev/null
END=$(date +%s%N)
ELAPSED=$(( (END - START) / 1000000 ))
echo -e "${G}done${N}"
echo -e "  256MB md5 hash time: ${Y}${ELAPSED}ms${N}"
echo ""

# ── DISK BENCHMARK ───────────────────────────────────────────
echo -e "  ${C}Disk I/O Benchmark${N}"; line
TMPF="/tmp/silentxdev_bench_$$"

echo -ne "  Write speed: "
WRITE=$(dd if=/dev/zero of="$TMPF" bs=1M count=512 oflag=direct 2>&1 | grep -oP '[0-9.]+ [MG]B/s' | tail -1)
echo -e "${Y}${WRITE:-N/A}${N}"

echo -ne "  Read speed:  "
READ=$(dd if="$TMPF" of=/dev/null bs=1M iflag=direct 2>&1 | grep -oP '[0-9.]+ [MG]B/s' | tail -1)
echo -e "${Y}${READ:-N/A}${N}"
rm -f "$TMPF"
echo ""

# ── NETWORK BENCHMARK ────────────────────────────────────────
echo -e "  ${C}Network Benchmark${N}"; line

# Ping
echo -ne "  Ping to 1.1.1.1:   "
PING=$(ping -c 3 1.1.1.1 2>/dev/null | tail -1 | awk -F'/' '{print $5"ms"}')
echo -e "${Y}${PING:-N/A}${N}"

# Download speed
echo -ne "  Download speed:    "
if command -v curl &>/dev/null; then
    DL=$(curl -s --max-time 15 -o /dev/null -w "%{speed_download}" \
        "https://speed.hetzner.de/100MB.bin" 2>/dev/null)
    DL_MB=$(echo "scale=2; ${DL:-0}/1048576" | bc 2>/dev/null)
    echo -e "${Y}${DL_MB:-N/A} MB/s${N}"
else
    echo -e "${GR}curl not found${N}"
fi

# Upload speed (simple)
echo -ne "  Upload speed:      "
if command -v curl &>/dev/null; then
    TMPUP=$(mktemp); dd if=/dev/urandom of="$TMPUP" bs=1M count=10 2>/dev/null
    UL=$(curl -s --max-time 15 -o /dev/null -w "%{speed_upload}" \
        -F "file=@${TMPUP}" https://httpbin.org/post 2>/dev/null)
    UL_MB=$(echo "scale=2; ${UL:-0}/1048576" | bc 2>/dev/null)
    rm -f "$TMPUP"
    echo -e "${Y}${UL_MB:-N/A} MB/s${N}"
else
    echo -e "${GR}curl not found${N}"
fi

echo ""
line
echo -e "  ${G}✔ Benchmark complete!${N}"
echo ""
pause
