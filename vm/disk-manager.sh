#!/usr/bin/env bash
# ============================================================
#   SilentXdev — Disk Partition Manager
# ============================================================
export LC_ALL=C.UTF-8
G=$'\033[1;38;5;82m'; Y=$'\033[1;38;5;220m'; C=$'\033[1;38;5;51m'
R=$'\033[1;38;5;196m'; P=$'\033[1;38;5;201m'; W=$'\033[1;38;5;255m'
DG=$'\033[0;38;5;238m'; N=$'\033[0m'

line()  { echo -e "${DG}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${N}"; }
pause() { read -rp "  ${W}Press [Enter] to continue...${N}" _; }

[[ "$EUID" -ne 0 ]] && echo -e "${R}✖ Run as root!${N}" && exit 1

# Install tools if needed
for t in parted lsblk fdisk; do
    command -v "$t" &>/dev/null || apt install -y parted util-linux 2>/dev/null && break
done

while true; do
    clear
    echo -e "${P}  💽 Disk Partition Manager — SilentXdev${N}"; line; echo ""
    echo -e "  ${Y}1)${N}  List all disks + partitions"
    echo -e "  ${Y}2)${N}  Show disk usage tree (ncdu-style)"
    echo -e "  ${Y}3)${N}  Show disk info (fdisk -l)"
    echo -e "  ${Y}4)${N}  Extend partition (grow to fill disk)"
    echo -e "  ${Y}5)${N}  Mount a partition"
    echo -e "  ${Y}6)${N}  Unmount a partition"
    echo -e "  ${Y}7)${N}  View /etc/fstab"
    echo -e "  ${Y}8)${N}  Check filesystem (fsck)"
    echo -e "  ${Y}9)${N}  Open parted interactively ${R}(expert)${N}"
    echo ""
    echo -e "  ${DG}[0] ← Back${N}"; echo ""
    read -rp "  ❯ " o
    case $o in
        1)
            echo ""
            lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINT,UUID 2>/dev/null
            echo ""
            df -hT | grep -v tmpfs
            pause ;;
        2)
            if command -v ncdu &>/dev/null; then
                ncdu /
            else
                echo -e "${Y}  Installing ncdu...${N}"
                apt install -y ncdu 2>/dev/null && ncdu / || \
                    du -h --max-depth=2 / 2>/dev/null | sort -rh | head -30
            fi
            pause ;;
        3) fdisk -l 2>/dev/null; pause ;;
        4)
            lsblk
            echo ""
            read -rp "  ❯ Partition to extend (e.g. /dev/sda1): " PART
            read -rp "  ❯ Disk device (e.g. /dev/sda): " DISK
            echo -e "${Y}➜ Growing partition...${N}"
            growpart "$DISK" "${PART##*[a-z]}" 2>/dev/null || parted "$DISK" resizepart "${PART##*[a-z]}" 100%
            FSTYPE=$(blkid -o value -s TYPE "$PART" 2>/dev/null)
            case "$FSTYPE" in
                ext4|ext3|ext2) resize2fs "$PART" ;;
                xfs)            xfs_growfs "$PART" ;;
                btrfs)          btrfs filesystem resize max "$PART" ;;
                *)              echo -e "${Y}  Manually resize filesystem: ${FSTYPE}${N}" ;;
            esac
            echo -e "${G}✔ Done!${N}"; pause ;;
        5)
            lsblk; echo ""
            read -rp "  ❯ Partition to mount (e.g. /dev/sdb1): " PART
            read -rp "  ❯ Mount point (e.g. /mnt/data): " MP
            mkdir -p "$MP"
            mount "$PART" "$MP" && echo -e "${G}✔ Mounted ${PART} at ${MP}${N}" || echo -e "${R}Failed!${N}"
            pause ;;
        6)
            df -h; echo ""
            read -rp "  ❯ Mount point to unmount: " MP
            umount "$MP" && echo -e "${G}✔ Unmounted${N}" || echo -e "${R}Failed!${N}"
            pause ;;
        7) cat /etc/fstab; pause ;;
        8)
            lsblk; echo ""
            read -rp "  ❯ Partition to check (e.g. /dev/sda1): " PART
            echo -e "${Y}➜ Checking ${PART}...${N}"
            fsck -n "$PART" 2>/dev/null; pause ;;
        9) parted ;;
        0) break ;;
        *) echo -e "${R}Invalid${N}"; sleep 1 ;;
    esac
done
