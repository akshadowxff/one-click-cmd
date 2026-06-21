#!/usr/bin/env bash
# ============================================================
#   SilentXdev — QEMU VM Snapshot Manager
# ============================================================
export LC_ALL=C.UTF-8
G=$'\033[1;38;5;82m'; Y=$'\033[1;38;5;220m'; C=$'\033[1;38;5;51m'
R=$'\033[1;38;5;196m'; P=$'\033[1;38;5;201m'; W=$'\033[1;38;5;255m'
DG=$'\033[0;38;5;238m'; GR=$'\033[0;38;5;244m'; N=$'\033[0m'

line()  { echo -e "${DG}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${N}"; }
pause() { read -rp "  ${W}Press [Enter] to continue...${N}" _; }

VM_DIR="${VM_DIR:-$HOME/vms}"

[[ "$EUID" -ne 0 ]] && echo -e "${R}✖ Run as root!${N}" && exit 1
command -v qemu-img &>/dev/null || { echo -e "${R}✖ qemu-img not found!${N}"; pause; exit 1; }

pick_vm() {
    echo ""
    echo -e "  ${C}Available VMs:${N}"
    mapfile -t IMGS < <(find "$VM_DIR" -name "*.img" -o -name "*.qcow2" 2>/dev/null | sort)
    if [[ ${#IMGS[@]} -eq 0 ]]; then
        echo -e "  ${R}No VM images found in ${VM_DIR}${N}"; return 1
    fi
    for i in "${!IMGS[@]}"; do
        SIZE=$(du -h "${IMGS[$i]}" 2>/dev/null | awk '{print $1}')
        printf "  ${Y}%d)${N}  %-40s ${GR}%s${N}\n" "$((i+1))" "$(basename ${IMGS[$i]})" "$SIZE"
    done
    echo ""
    read -rp "  ❯ Select VM number: " num
    [[ ! "$num" =~ ^[0-9]+$ ]] || (( num < 1 || num > ${#IMGS[@]} )) && echo -e "${R}Invalid${N}" && return 1
    SELECTED_IMG="${IMGS[$((num-1))]}"
    return 0
}

while true; do
    clear
    echo -e "${P}  📸 QEMU Snapshot Manager — SilentXdev${N}"; line; echo ""
    echo -e "  VM directory: ${C}${VM_DIR}${N}"; echo ""
    echo -e "  ${Y}1)${N}  List snapshots of a VM"
    echo -e "  ${Y}2)${N}  Create snapshot"
    echo -e "  ${Y}3)${N}  Restore snapshot"
    echo -e "  ${Y}4)${N}  Delete snapshot"
    echo -e "  ${Y}5)${N}  Export VM image (backup copy)"
    echo -e "  ${Y}6)${N}  Convert image format"
    echo -e "  ${Y}7)${N}  Show image info"
    echo ""
    echo -e "  ${DG}[0] ← Back${N}"; echo ""
    read -rp "  ❯ " o
    case $o in
        1)
            pick_vm || { pause; continue; }
            echo ""
            echo -e "  ${C}Snapshots for: $(basename $SELECTED_IMG)${N}"
            qemu-img snapshot -l "$SELECTED_IMG"
            pause ;;
        2)
            pick_vm || { pause; continue; }
            if pgrep -f "qemu-system.*$(basename $SELECTED_IMG)" &>/dev/null; then
                echo -e "${R}✖ VM is running! Stop it first.${N}"; pause; continue
            fi
            read -rp "  ❯ Snapshot name: " SNAP
            SNAP="${SNAP:-snap_$(date +%Y%m%d_%H%M%S)}"
            qemu-img snapshot -c "$SNAP" "$SELECTED_IMG" \
                && echo -e "${G}✔ Snapshot '${SNAP}' created!${N}" \
                || echo -e "${R}✖ Failed!${N}"
            pause ;;
        3)
            pick_vm || { pause; continue; }
            qemu-img snapshot -l "$SELECTED_IMG"
            echo ""
            read -rp "  ❯ Snapshot name to restore: " SNAP
            read -rp "  ${R}WARNING: This overwrites current state. Continue? (yes/N): ${N}" c
            [[ "$c" != "yes" ]] && continue
            qemu-img snapshot -a "$SNAP" "$SELECTED_IMG" \
                && echo -e "${G}✔ Restored to '${SNAP}'!${N}" \
                || echo -e "${R}✖ Failed!${N}"
            pause ;;
        4)
            pick_vm || { pause; continue; }
            qemu-img snapshot -l "$SELECTED_IMG"
            echo ""
            read -rp "  ❯ Snapshot name to delete: " SNAP
            qemu-img snapshot -d "$SNAP" "$SELECTED_IMG" \
                && echo -e "${G}✔ Snapshot '${SNAP}' deleted!${N}" \
                || echo -e "${R}✖ Failed!${N}"
            pause ;;
        5)
            pick_vm || { pause; continue; }
            DEFAULT_OUT="${VM_DIR}/backup_$(basename $SELECTED_IMG .img)_$(date +%Y%m%d).qcow2"
            read -rp "  ❯ Output path [${DEFAULT_OUT}]: " OUT
            OUT="${OUT:-$DEFAULT_OUT}"
            echo -e "${Y}➜ Exporting (this may take a while)...${N}"
            qemu-img convert -p -O qcow2 "$SELECTED_IMG" "$OUT" \
                && echo -e "${G}✔ Exported to: ${OUT}${N}" \
                || echo -e "${R}✖ Failed!${N}"
            pause ;;
        6)
            pick_vm || { pause; continue; }
            echo -e "  Target format: ${Y}1)${N} qcow2  ${Y}2)${N} raw  ${Y}3)${N} vmdk"
            read -rp "  ❯ " fmt
            case $fmt in 1) FMT="qcow2" ;; 2) FMT="raw" ;; 3) FMT="vmdk" ;; *) FMT="qcow2" ;; esac
            OUT="${SELECTED_IMG%.*}.${FMT}"
            qemu-img convert -p -O "$FMT" "$SELECTED_IMG" "$OUT" \
                && echo -e "${G}✔ Converted to: ${OUT}${N}" \
                || echo -e "${R}✖ Failed!${N}"
            pause ;;
        7)
            pick_vm || { pause; continue; }
            qemu-img info "$SELECTED_IMG"
            pause ;;
        0) break ;;
        *) echo -e "${R}Invalid${N}"; sleep 1 ;;
    esac
done
