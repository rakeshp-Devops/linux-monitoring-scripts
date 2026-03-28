#!/bin/bash
# cassandra_health.sh — Cassandra health check script
# Checks: node status, dropped messages, heap usage
# Deploy: cron every 5 minutes

TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')
LOG_PREFIX="[$TIMESTAMP] [CASSANDRA]"
ALERT_THRESHOLD_HEAP=75
EXIT_CODE=0

echo "$LOG_PREFIX ===== Health Check Start ====="

# 1. Node status
echo "$LOG_PREFIX Checking nodetool status..."
STATUS=$(nodetool status 2>/dev/null)
if [ $? -ne 0 ]; then
    echo "$LOG_PREFIX ERROR: nodetool status failed — Cassandra may be down"
    EXIT_CODE=1
else
    DOWN_NODES=$(echo "$STATUS" | grep -c "^DN" || true)
    if [ "$DOWN_NODES" -gt 0 ]; then
        echo "$LOG_PREFIX ALERT: $DOWN_NODES node(s) are DOWN"
        EXIT_CODE=1
    else
        echo "$LOG_PREFIX OK: All nodes are UP"
    fi
fi

# 2. Dropped messages
echo "$LOG_PREFIX Checking dropped messages..."
TPSTATS=$(nodetool tpstats 2>/dev/null)
DROPPED=$(echo "$TPSTATS" | awk '/Dropped/ {sum += $2} END {print sum+0}')
if [ "$DROPPED" -gt 0 ]; then
    echo "$LOG_PREFIX ALERT: $DROPPED dropped messages detected"
    echo "$TPSTATS" | grep -E "Dropped|READ|WRITE|MUTATION"
    EXIT_CODE=1
else
    echo "$LOG_PREFIX OK: No dropped messages"
fi

# 3. Heap usage
echo "$LOG_PREFIX Checking heap usage..."
HEAP_INFO=$(nodetool info 2>/dev/null | grep -i "heap")
HEAP_USED=$(echo "$HEAP_INFO" | grep "Heap Memory" | awk '{print $NF}' | cut -d'/' -f1 | tr -d ' ')
HEAP_MAX=$(echo "$HEAP_INFO" | grep "Heap Memory" | awk '{print $NF}' | cut -d'/' -f2 | tr -d ' ')

if [ -n "$HEAP_USED" ] && [ -n "$HEAP_MAX" ]; then
    HEAP_PCT=$(echo "scale=0; $HEAP_USED * 100 / $HEAP_MAX" | bc 2>/dev/null || echo "0")
    echo "$LOG_PREFIX Heap: ${HEAP_USED}MB / ${HEAP_MAX}MB (${HEAP_PCT}%)"
    if [ "$HEAP_PCT" -ge "$ALERT_THRESHOLD_HEAP" ]; then
        echo "$LOG_PREFIX ALERT: Heap usage ${HEAP_PCT}% exceeds threshold ${ALERT_THRESHOLD_HEAP}%"
        EXIT_CODE=1
    else
        echo "$LOG_PREFIX OK: Heap usage ${HEAP_PCT}%"
    fi
fi

echo "$LOG_PREFIX ===== Health Check End — Exit: $EXIT_CODE ====="
exit $EXIT_CODE
