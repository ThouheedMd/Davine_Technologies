#!/bin/bash
# cpu_stress.sh - Controlled CPU load for the Week 8 monitoring activity.
# Starts N busy-loop workers that stop automatically after the given time.
# Usage:  ./cpu_stress.sh [workers] [seconds]      (default: all cores, 300 s)
#         ./cpu_stress.sh stop                     (stop immediately)

PIDFILE=/tmp/cpu_stress.pids
log() { logger -t cpu_stress "$1" 2>/dev/null; echo "[$(date '+%F %T')] $1"; }

stop_all() {
    if [ -f "$PIDFILE" ]; then
        while read -r pid; do kill "$pid" 2>/dev/null; done < "$PIDFILE"
        rm -f "$PIDFILE"
        log "CPU stress stopped - server restored to normal operation"
    else
        echo "No stress workers running."
    fi
}

if [ "$1" = "stop" ]; then stop_all; exit 0; fi

WORKERS="${1:-$(nproc)}"
SECONDS_TO_RUN="${2:-300}"

if [ -f "$PIDFILE" ]; then echo "Already running. Use: $0 stop"; exit 1; fi

log "CPU stress started: $WORKERS worker(s) for ${SECONDS_TO_RUN}s (controlled test)"
: > "$PIDFILE"
for _ in $(seq "$WORKERS"); do
    timeout "$SECONDS_TO_RUN" bash -c 'while :; do :; done' &
    echo $! >> "$PIDFILE"
done
echo "Workers started. Watch Prometheus/Grafana. Auto-stop in ${SECONDS_TO_RUN}s, or run: $0 stop"
