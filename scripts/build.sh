#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"
KERNEL="$ROOT_DIR/build/kernel/linux-6.12.25/arch/x86/boot/bzImage"
ISO_DIR="$ROOT_DIR/iso"
CONFIG_DIR="$ROOT_DIR/config"
OUTPUT_ISO="$ROOT_DIR/umbrella-os.iso"

[ -f "$KERNEL" ] || { echo "[ERROR] Kernel not found: $KERNEL"; exit 1; }

echo "==> [$(date +%H:%M:%S)] Cleaning old artifacts..."
rm -f "$ISO_DIR/boot/vmlinuz" "$ISO_DIR/boot/initramfs.img" "$OUTPUT_ISO"
rm -rf "$ISO_DIR/grub-files"

echo "==> [$(date +%H:%M:%S)] Copying kernel..."
cp "$KERNEL" "$ISO_DIR/boot/vmlinuz"

echo "==> [$(date +%H:%M:%S)] Installing mkinitcpio hook..."
sed "s|@ROOT_DIR@|$ROOT_DIR|g" "$ROOT_DIR/scripts/mkinitcpio-hook-umbrella" | \
    sudo tee /etc/initcpio/install/umbrella >/dev/null

touch "$ISO_DIR/boot/initramfs.img"
echo "==> [$(date +%H:%M:%S)] Building initramfs with mkinitcpio..."
KVER="$(ls /lib/modules/ | grep lts | tail -1)"
[ -n "$KVER" ] || KVER="$(uname -r)"
sudo mkinitcpio -k "$KVER" -c "$CONFIG_DIR/mkinitcpio.conf" -g "$ISO_DIR/boot/initramfs.img"

echo "==> [$(date +%H:%M:%S)] Building ISO with grub-mkrescue..."
grub-mkrescue -o "$OUTPUT_ISO" "$ISO_DIR"

echo "==> [$(date +%H:%M:%S)] Done: $OUTPUT_ISO"
