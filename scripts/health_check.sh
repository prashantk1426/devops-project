#!/bin/bash
# Checks disk, memory, CPU load and the app's /health endpoint, and logs each result with a timestamp.
# Exit code: 0 = all OK, 1 = at least one warning, 2 = a required command is missing.
set -uo pipefail

LOG_FILE="${LOG_FILE:-/var/log/devops-health.log}"
APP_URL="${APP_URL:-http://localhost/health}"
THRESHOLD_DISK="${THRESHOLD_DISK:-90}"
THRESHOLD_MEM="${THRESHOLD_MEM:-90}"
WARNINGS=0

for cmd in df free awk curl nproc; do
    command -v "$cmd" >/dev/null || { echo "Missing required command: $cmd" >&2; exit 2; }
done

# Use a log in the home directory if the default one is not writable
if ! touch "$LOG_FILE" 2>/dev/null; then
    LOG_FILE="$HOME/devops-health.log"
    echo "Cannot write to the default log, using $LOG_FILE" >&2
fi

log() { echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a "$LOG_FILE"; }
warn() { WARNINGS=$((WARNINGS + 1)); log "WARNING: $1"; }

DISK=$(df / | awk 'NR==2 {gsub("%",""); print $5}')
if [ "$DISK" -ge "$THRESHOLD_DISK" ]; then
    warn "Disk usage is at ${DISK}% (threshold ${THRESHOLD_DISK}%)"
else
    log "OK: Disk usage is at ${DISK}%"
fi

MEM=$(free | awk '/^Mem:/ {printf "%.0f", $3/$2*100}')
if [ "$MEM" -ge "$THRESHOLD_MEM" ]; then
    warn "Memory usage is at ${MEM}% (threshold ${THRESHOLD_MEM}%)"
else
    log "OK: Memory usage is at ${MEM}%"
fi

LOAD=$(awk '{print $1}' /proc/loadavg)
CORES=$(nproc)
if awk -v l="$LOAD" -v c="$CORES" 'BEGIN { exit !(l > c) }'; then
    warn "CPU load is ${LOAD} on ${CORES} cores"
else
    log "OK: CPU load is ${LOAD}"
fi

STATUS=$(curl -s -o /dev/null -m 5 -w '%{http_code}' "$APP_URL" || true)
if [ "$STATUS" = "200" ]; then
    log "OK: App health check passed (HTTP 200)"
else
    warn "App health check failed (HTTP ${STATUS:-none}) at $APP_URL"
fi

echo "Health check complete. Log: $LOG_FILE. Warnings: $WARNINGS"
[ "$WARNINGS" -eq 0 ] || exit 1
