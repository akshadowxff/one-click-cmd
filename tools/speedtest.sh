#!/usr/bin/env bash
G=$'\033[32m'; Y=$'\033[33m'; C=$'\033[36m'; N=$'\033[0m'
clear; echo -e "${C}  ⚡ SilentXdev Speed Test${N}"; echo ""
echo -e "${C}1)${N} Internet (Speedtest CLI)  ${C}2)${N} Disk I/O  ${C}3)${N} CPU  ${C}4)${N} All"
read -rp "Select: " o
case $o in
    1|4) command -v speedtest &>/dev/null || { curl -s https://packagecloud.io/install/repositories/ookla/speedtest-cli/script.deb.sh | bash; apt install -y speedtest; }; speedtest ;;
esac
case $o in
    2|4) echo -e "${Y}Disk I/O (write 512MB):${N}"; dd if=/dev/zero of=/tmp/sx_bench bs=1M count=512 conv=fdatasync 2>&1 | tail -1; rm -f /tmp/sx_bench ;;
esac
case $o in
    3|4) apt install -y sysbench -q 2>/dev/null; echo -e "${Y}CPU (10k primes):${N}"; sysbench --test=cpu --cpu-max-prime=10000 run | grep "total time" ;;
esac
read -rp "Press [Enter]..." _
