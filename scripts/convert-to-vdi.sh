#!/usr/bin/env bash
#
# convert-to-vdi.sh
#
# Turns the downloaded backup (hetzner_sda.img.gz) into a VirtualBox disk (hetzner_sda.vdi).
#
# Note: We first tried to send the data directly from "gunzip" into VBoxManage
# (gunzip -c ... | VBoxManage convertfromraw stdin ...). On Windows with Git Bash
# this got stuck. Unpacking to a normal file first works reliably, but it needs
# free space for the full disk size (about 41 GB) for a short time.
#
# How to run (in Git Bash, inside the project folder):
#   ./scripts/convert-to-vdi.sh
#

set -euo pipefail

# --- Settings ---
OUT_DIR="${OUT_DIR:-images}"
NAME="${NAME:-hetzner_sda}"

# Find VBoxManage (VirtualBox command line tool)
if command -v VBoxManage >/dev/null 2>&1; then
  VBOXMANAGE="VBoxManage"
else
  VBOXMANAGE="${VBOXMANAGE:-/c/Program Files/Oracle/VirtualBox/VBoxManage.exe}"
fi

GZ="$OUT_DIR/$NAME.img.gz"
RAW="$OUT_DIR/$NAME.img"
VDI="$OUT_DIR/$NAME.vdi"

for f in "$RAW" "$VDI"; do
  if [ -e "$f" ]; then
    echo "ERROR: $f already exists. Move or delete it first."
    exit 1
  fi
done

echo "[1/3] Unpacking the backup (this creates a big file for a short time)..."
gunzip -k "$GZ"

if [ -f "$OUT_DIR/$NAME.size" ]; then
  expected=$(tr -d '[:space:]' < "$OUT_DIR/$NAME.size")
  actual=$(wc -c < "$RAW" | tr -d '[:space:]')
  if [ "$expected" != "$actual" ]; then
    echo "ERROR: size is $actual bytes, expected $expected bytes."
    exit 1
  fi
  echo "OK: size matches the original disk ($actual bytes)"
fi

echo "[2/3] Converting to VirtualBox format (no progress is shown, please wait)..."
"$VBOXMANAGE" convertfromraw "$RAW" "$VDI" --format VDI

echo "[3/3] Removing the big unpacked file..."
rm "$RAW"

echo
echo "Done. VirtualBox disk: $VDI"
ls -lh "$OUT_DIR"
