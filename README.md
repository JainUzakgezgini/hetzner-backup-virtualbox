# Hetzner Cloud Server Backup to VirtualBox

Hetzner does not let you download backups or snapshots of a cloud server. This project shows a simple way to make a **downloadable full disk backup** of a Hetzner cloud server using only **root SSH access**, and to **restore it in VirtualBox** on a local Windows laptop.

- No extra software is installed on the server.
- The server is not stopped or restarted.
- No backup file is stored on the server: the disk is compressed and sent directly to the laptop.

Tested with: Hetzner cloud server (Ubuntu 24.04, WordPress, 41 GB disk), Windows 11, Git Bash and VirtualBox 7.2.20.

## How it works (short version)

1. **Back up:** Read the whole server disk with `dd`, compress it with `gzip` and download it over SSH into one file.
   ```bash
   ./scripts/backup.sh
   ```
2. **Convert:** Unpack the file and convert it to a VirtualBox disk (`.vdi`).
   ```bash
   ./scripts/convert-to-vdi.sh
   ```
3. **Create a VM** in VirtualBox (Linux / Ubuntu 64-bit, EFI off), attach the `.vdi` disk, set the network card's MAC address to the server's MAC address and add port forwarding (2222 → 22, 80 → 80, 443 → 443, host IP 127.0.0.1).
4. **Start the VM** and log in with the same SSH key:
   ```bash
   ssh -i ~/.ssh/hetzner_komvux -p 2222 root@127.0.0.1
   ```
5. **Adjust the copy** (only in the VM):
   ```bash
   ssh -i ~/.ssh/hetzner_komvux -p 2222 root@127.0.0.1 'bash -s' < scripts/vm-adjustments.sh
   ```
6. **Test:** Add `127.0.0.1 wordpress.multinomial.se` to the Windows hosts file and open the website in the browser. Remove the line after the test.

## Scripts

| Script | What it does |
|---|---|
| `scripts/collect-server-info.sh` | Reads information about the server (changes nothing) |
| `scripts/backup.sh` | Downloads a database dump and the full disk backup, and checks them |
| `scripts/convert-to-vdi.sh` | Turns the backup into a VirtualBox disk |
| `scripts/vm-adjustments.sh` | Small changes inside the VM only (with a safety check) |

## ⚠️ Security

- SSH keys, disk images, VM disks and database dumps are **never** committed (see `.gitignore`).
- A full disk backup also copies any security problems. The server in this project had been hacked, so the restored VM was treated as untrusted and only reachable from localhost.
