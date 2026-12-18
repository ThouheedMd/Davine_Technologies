#!/bin/bash
# harden.sh - Apply basic Linux hardening (Ubuntu/Debian). Idempotent; backs up changed files.
# Usage: sudo ./harden.sh --dry-run   (show what would change)
#        sudo ./harden.sh             (apply)
# WARNING: make sure SSH key login works BEFORE disabling password authentication,
#          otherwise you can lock yourself out.

DRY=0; [ "$1" = "--dry-run" ] && DRY=1
[ "$EUID" -ne 0 ] && { echo "Run as root (sudo)."; exit 1; }
run() { if [ $DRY -eq 1 ]; then echo "[dry-run] $*"; else eval "$@"; fi; }
BACKUP_DIR=/root/hardening-backup-$(date +%Y%m%d_%H%M%S)
run "mkdir -p $BACKUP_DIR"

set_sshd() {   # set_sshd Key Value
  [ -f /etc/ssh/sshd_config ] || { echo "  (sshd_config not found - install openssh-server first; skipping $1)"; return; }
  run "cp -n /etc/ssh/sshd_config $BACKUP_DIR/sshd_config 2>/dev/null"
  if grep -qEi "^\s*#?\s*$1\s" /etc/ssh/sshd_config; then
    run "sed -i -E 's|^\s*#?\s*$1\s.*|$1 $2|' /etc/ssh/sshd_config"
  else
    run "echo '$1 $2' >> /etc/ssh/sshd_config"
  fi
}

echo "== 1. Update the system =="
run "apt-get update -y && apt-get upgrade -y"

echo "== 2. Harden SSH =="
set_sshd PermitRootLogin no
set_sshd PasswordAuthentication no
set_sshd MaxAuthTries 3
set_sshd X11Forwarding no
run "sshd -t && systemctl reload ssh 2>/dev/null || systemctl reload sshd 2>/dev/null || true"

echo "== 3. Firewall (UFW): deny incoming, allow SSH and HTTP/HTTPS =="
run "apt-get install -y ufw"
run "ufw default deny incoming && ufw default allow outgoing"
run "ufw allow 22/tcp && ufw allow 80/tcp && ufw allow 443/tcp"
run "ufw --force enable"

echo "== 4. Fail2ban (brute-force protection) =="
run "apt-get install -y fail2ban"
run "systemctl enable --now fail2ban"

echo "== 5. Automatic security updates =="
run "apt-get install -y unattended-upgrades"
run "dpkg-reconfigure -f noninteractive unattended-upgrades"

echo "== 6. Kernel network hardening (sysctl) =="
run "cat > /etc/sysctl.d/99-hardening.conf <<'SYS'
net.ipv4.conf.all.rp_filter = 1
net.ipv4.conf.all.accept_redirects = 0
net.ipv4.conf.all.send_redirects = 0
net.ipv4.icmp_echo_ignore_broadcasts = 1
net.ipv4.tcp_syncookies = 1
SYS"
run "sysctl --system >/dev/null"

echo "== 7. File permissions =="
run "chmod 640 /etc/shadow && chmod 644 /etc/passwd"

echo "Done. Backups in $BACKUP_DIR. Re-run ./linux_audit.sh to verify."
