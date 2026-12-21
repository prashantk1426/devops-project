#!/bin/bash

# Configuration
LOG_FILE="/var/log/devops-health.log"
THRESHOLD_DISK=90
THRESHOLD_MEM=90
APP_URL="http://localhost/health"

# Function to log messages
log_message() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a "$LOG_FILE"
}

# 1. Check Disk Usage
DISK_USAGE=$(df / | tail -1 | awk '{print $5}' | sed 's/%//')
if [ "$DISK_USAGE" -ge "$THRESHOLD_DISK" ]; then
    log_message "WARNING: Disk usage is at ${DISK_USAGE}% (Threshold: ${THRESHOLD_DISK}%)"
else
    log_message "OK: Disk usage is at ${DISK_USAGE}%"
fi

# 2. Check Memory Usage
MEM_USAGE=$(free | grep Mem | awk '{printf "%.0f", $3/$2 * 100.0}')
if [ "$MEM_USAGE" -ge "$THRESHOLD_MEM" ]; then
    log_message "WARNING: Memory usage is at ${MEM_USAGE}% (Threshold: ${THRESHOLD_MEM}%)"
else
    log_message "OK: Memory usage is at ${MEM_USAGE}%"
fi

# 3. Check CPU Load (1-minute average)
CPU_LOAD=$(cat /proc/loadavg | awk '{print $1}')
# Simple threshold check (e.g., if load > number of cores, assume high)
NUM_CORES=$(nproc)
if (( $(echo "$CPU_LOAD > $NUM_CORES" | bc -l) )); then
    log_message "WARNING: CPU load is high at ${CPU_LOAD} (Cores: ${NUM_CORES})"
else
    log_message "OK: CPU load is ${CPU_LOAD}"
fi

# 4. Check App Health Endpoint
HTTP_STATUS=$(curl -s -o /dev/null -w "%{http_code}" "$APP_URL")
if [ "$HTTP_STATUS" -eq 200 ]; then
    log_message "OK: App health check passed (HTTP ${HTTP_STATUS})"
else
    log_message "WARNING: App health check failed (HTTP ${HTTP_STATUS})"
fi

echo "Health check complete. Log saved to $LOG_FILE"
