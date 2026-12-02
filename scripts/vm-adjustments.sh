#!/usr/bin/env bash
#
# vm-adjustments.sh
#
# Small changes that are needed ONLY in the restored VirtualBox copy.
# NEVER run this on the real Hetzner server.
#
# How to run (in Git Bash, inside the project folder, while the VM is running):
#   ssh -i ~/.ssh/hetzner_komvux -p 2222 root@127.0.0.1 'bash -s' < scripts/vm-adjustments.sh
#

set -euo pipefail

NEW_HOSTNAME="${NEW_HOSTNAME:-komvux-local-vm}"

# Safety check: VirtualBox NAT gives the VM an address that starts with 10.0.2.
if ! ip -4 addr show | grep -q "inet 10\.0\.2\."; then
  echo "STOP: This machine does not have a 10.0.2.x address."
  echo "It does not look like the VirtualBox copy. Nothing was changed."
  exit 1
fi

echo "[1/3] Disabling cloud-init (the VM is not in Hetzner anymore)..."
touch /etc/cloud/cloud-init.disabled

echo "[2/3] Giving the copy its own name: $NEW_HOSTNAME"
hostnamectl set-hostname "$NEW_HOSTNAME"

echo "[3/3] Turning off the Hetzner WordPress setup wizard at login..."
sed -i 's|^/opt/hcloud/wp_setup.sh|# &|' /root/.bashrc
grep -n wp_setup /root/.bashrc || true

echo
echo "Checking the WordPress services:"
systemctl is-active apache2 mysql
