#!/bin/bash
# investigate.sh - Quick triage commands for a high-CPU alert.
echo "=== Load average and uptime ==="; uptime
echo; echo "=== Top 5 CPU-consuming processes ==="; ps -eo pid,user,%cpu,%mem,etime,cmd --sort=-%cpu | head -6
echo; echo "=== Memory ==="; free -h
echo; echo "=== Disk ==="; df -h / | tail -1
echo; echo "=== Recent cpu_stress log entries ==="
if command -v journalctl >/dev/null 2>&1; then journalctl -t cpu_stress --no-pager -n 10 2>/dev/null
else grep cpu_stress /var/log/syslog 2>/dev/null | tail -10; fi
echo; echo "=== Recent warnings/errors in the system log ==="
if command -v journalctl >/dev/null 2>&1; then journalctl -p warning --since "15 min ago" --no-pager -n 10 2>/dev/null
else tail -n 10 /var/log/syslog 2>/dev/null; fi
