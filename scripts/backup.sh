#!/usr/bin/env bash
#
# backup.sh
#
# Creates a downloadable full disk backup of a Hetzner cloud server.
# The server keeps running. Nothing is stopped and no files are written on the server.
#
# What it does:
#   1. Downloads a database dump (a safe copy of the WordPress database)
#   2. Reads the WHOLE disk of the server with "dd", compresses it with "gzip"
#      and downloads it over SSH into one file
#   3. Checks that the downloaded file is not broken
#   4. Saves a checksum (fingerprint) and the original disk size
#
# How to run (in Git Bash, inside the project folder):
#   ./scripts/backup.sh
#
# Result (in the "images" folder):
#   hetzner_sda.img.gz         <- the backup file (whole disk, compressed)
#   hetzner_sda.img.gz.sha256  <- checksum of the backup file
#   hetzner_sda.size           <- size of the original disk in bytes
#   all-databases.sql          <- database dump
#

set -euo pipefail

# --- Settings (change these if your server or key is different) ---
SERVER="${SERVER:-root@wordpress.multinomial.se}"
KEY="${KEY:-$HOME/.ssh/hetzner_komvux}"
DISK="${DISK:-/dev/sda}"          # the whole disk, NOT a partition like /dev/sda1
OUT_DIR="${OUT_DIR:-images}"
NAME="${NAME:-hetzner_sda}"

SSH_OPTS=(-o ServerAliveInterval=30 -i "$KEY")

mkdir -p "$OUT_DIR"

if [ -e "$OUT_DIR/$NAME.img.gz" ]; then
  echo "ERROR: $OUT_DIR/$NAME.img.gz already exists. Move or delete it first."
  exit 1
fi

echo "[1/4] Downloading a database dump..."
ssh "${SSH_OPTS[@]}" "$SERVER" \
  'mysqldump --all-databases --single-transaction --routines --events' \
  > "$OUT_DIR/all-databases.sql"
ls -lh "$OUT_DIR/all-databases.sql"

echo "[2/4] Copying the whole disk ($DISK). This can take a while..."
ssh "${SSH_OPTS[@]}" "$SERVER" "blockdev --getsize64 $DISK" > "$OUT_DIR/$NAME.size"
ssh "${SSH_OPTS[@]}" "$SERVER" "dd if=$DISK bs=4M status=progress | gzip -c" \
  > "$OUT_DIR/$NAME.img.gz"

echo "[3/4] Checking that the backup file is not broken..."
gzip -t "$OUT_DIR/$NAME.img.gz"
echo "OK: archive is intact"

echo "[4/4] Saving the checksum..."
( cd "$OUT_DIR" && sha256sum "$NAME.img.gz" | tee "$NAME.img.gz.sha256" )

echo
echo "Done. Original disk size: $(cat "$OUT_DIR/$NAME.size") bytes"
ls -lh "$OUT_DIR"
