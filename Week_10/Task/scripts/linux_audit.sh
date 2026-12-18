#!/bin/bash
# linux_audit.sh - READ-ONLY basic Linux security audit. Makes no changes.
# Usage: sudo ./linux_audit.sh

PASS=0; WARN=0
ok()   { echo "  [PASS] $1"; PASS=$((PASS+1)); }
warn() { echo "  [WARN] $1"; WARN=$((WARN+1)); }
sshd_val() { grep -Ei "^\s*$1\s" /etc/ssh/sshd_config 2>/dev/null | tail -1 | awk '{print tolower($2)}'; }

echo "== 1. SSH configuration =="
if [ -f /etc/ssh/sshd_config ]; then
  [ "$(sshd_val PermitRootLogin)" = "no" ] && ok "Root login disabled" || warn "PermitRootLogin is not 'no'"
  [ "$(sshd_val PasswordAuthentication)" = "no" ] && ok "Password authentication disabled" || warn "PasswordAuthentication is not 'no' (use SSH keys)"
  [ -n "$(sshd_val MaxAuthTries)" ] && [ "$(sshd_val MaxAuthTries)" -le 4 ] 2>/dev/null && ok "MaxAuthTries <= 4" || warn "MaxAuthTries not set to 4 or less"
else
  warn "sshd_config not found (SSH server not installed?)"
fi

echo "== 2. Firewall =="
if command -v ufw >/dev/null 2>&1 && ufw status 2>/dev/null | grep -q "Status: active"; then ok "UFW firewall active"; else warn "No active firewall (install and enable ufw)"; fi

echo "== 3. Users and passwords =="
EMPTY=$(awk -F: '($2==""){print $1}' /etc/shadow 2>/dev/null)
[ -z "$EMPTY" ] && ok "No accounts with empty passwords" || warn "Accounts with empty password: $EMPTY"
UID0=$(awk -F: '($3==0 && $1!="root"){print $1}' /etc/passwd)
[ -z "$UID0" ] && ok "Only root has UID 0" || warn "Extra UID 0 accounts: $UID0"

echo "== 4. File permissions =="
[ "$(stat -c %a /etc/shadow 2>/dev/null)" -le 640 ] 2>/dev/null && ok "/etc/shadow permissions OK" || warn "/etc/shadow permissions too open"
WW=$(find /etc -xdev -type f -perm -0002 2>/dev/null | head -5)
[ -z "$WW" ] && ok "No world-writable files in /etc" || warn "World-writable files in /etc: $WW"

echo "== 5. Updates and brute-force protection =="
dpkg -l unattended-upgrades 2>/dev/null | grep -q '^ii' && ok "unattended-upgrades installed" || warn "unattended-upgrades not installed (automatic security updates)"
(dpkg -l fail2ban 2>/dev/null | grep -q '^ii') && ok "fail2ban installed" || warn "fail2ban not installed"

echo "== 6. Listening ports =="
if command -v ss >/dev/null 2>&1; then ss -tuln | awk 'NR>1{print "  " $1, $5}' | sort -u | head -15; fi
echo; echo "Summary: $PASS passed, $WARN warnings"
