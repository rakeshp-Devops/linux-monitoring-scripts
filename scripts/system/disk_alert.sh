#!/bin/bash
# disk_alert.sh — Disk usage threshold monitor
# Alerts when any mount point exceeds threshold

WARN_THRESHOLD=70
CRIT_THRESHOLD=85
TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')
LOG_PREFIX="[$TIMESTAMP] [DISK]"
EXIT_CODE=0

echo "$LOG_PREFIX ===== Disk Check Start ====="

df -h --output=pcent,target | tail -n +2 | while read PCT MOUNT; do
    PCT_NUM=${PCT//%/}
    if [ "$PCT_NUM" -ge "$CRIT_THRESHOLD" ]; then
        echo "$LOG_PREFIX CRITICAL: $MOUNT is at ${PCT} (threshold: ${CRIT_THRESHOLD}%)"
        EXIT_CODE=1
    elif [ "$PCT_NUM" -ge "$WARN_THRESHOLD" ]; then
        echo "$LOG_PREFIX WARNING: $MOUNT is at ${PCT} (threshold: ${WARN_THRESHOLD}%)"
    else
        echo "$LOG_PREFIX OK: $MOUNT at ${PCT}"
    fi
done

echo "$LOG_PREFIX ===== Disk Check End ====="
exit $EXIT_CODE
