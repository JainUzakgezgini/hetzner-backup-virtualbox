#!/usr/bin/env bash
#
# collect-server-info.sh
#
# Reads basic information about the Hetzner server BEFORE the backup.
# It does not change anything on the server. It only reads information.
#
# How to run (in Git Bash, inside the project folder):
#   ./scripts/collect-server-info.sh > docs/server-info.txt
#

set -u

# --- Settings (change these if your server or key is different) ---
SERVER="${SERVER:-root@wordpress.multinomial.se}"
KEY="${KEY:-$HOME/.ssh/hetzner_komvux}"
DISK="${DISK:-/dev/sda}"

ssh -i "$KEY" "$SERVER" "
echo '== hostnamectl';        hostnamectl
echo '== block devices';      lsblk -f
echo '== disk size (bytes)';  blockdev --getsize64 $DISK
echo '== disk usage';         df -h
echo '== fstab';              cat /etc/fstab
echo '== netplan';            cat /etc/netplan/*.yaml
echo '== network interfaces'; ip -br link
echo '== boot mode';          ls /sys/firmware/efi >/dev/null 2>&1 && echo UEFI || echo BIOS
echo '== kernel cmdline';     cat /proc/cmdline
echo '== services';           systemctl list-units --type=service --state=running | grep -Ei 'apache|nginx|mysql|maria|php'
" 2>&1
