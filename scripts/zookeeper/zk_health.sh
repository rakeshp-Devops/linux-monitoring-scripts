#!/bin/bash
# zk_health.sh — ZooKeeper health check script
# Checks: ruok, mode, latency, outstanding requests
# Deploy: cron every 5 minutes

ZK_HOSTS=("localhost")   # Add your ZK hosts here
ZK_PORT=2181
TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')
LOG_PREFIX="[$TIMESTAMP] [ZOOKEEPER]"
EXIT_CODE=0

echo "$LOG_PREFIX ===== Health Check Start ====="

for HOST in "${ZK_HOSTS[@]}"; do
    echo "$LOG_PREFIX Checking $HOST:$ZK_PORT ..."

    # ruok check
    RUOK=$(echo "ruok" | nc -w 3 "$HOST" "$ZK_PORT" 2>/dev/null)
    if [ "$RUOK" != "imok" ]; then
        echo "$LOG_PREFIX ERROR: $HOST not responding to ruok (got: '$RUOK')"
        EXIT_CODE=1
        continue
    fi
    echo "$LOG_PREFIX OK: $HOST is alive (ruok=imok)"

    # stat check
    STAT=$(echo "stat" | nc -w 3 "$HOST" "$ZK_PORT" 2>/dev/null)
    MODE=$(echo "$STAT" | grep "Mode:" | awk '{print $2}')
    CONNECTIONS=$(echo "$STAT" | grep "Connections:" | awk '{print $2}')
    echo "$LOG_PREFIX $HOST — Mode: $MODE | Connections: $CONNECTIONS"

    # latency check
    AVG_LAT=$(echo "mntr" | nc -w 3 "$HOST" "$ZK_PORT" 2>/dev/null | grep "zk_avg_latency" | awk '{print $2}')
    OUTSTANDING=$(echo "mntr" | nc -w 3 "$HOST" "$ZK_PORT" 2>/dev/null | grep "zk_outstanding_requests" | awk '{print $2}')
    echo "$LOG_PREFIX $HOST — Avg latency: ${AVG_LAT}ms | Outstanding: $OUTSTANDING"

    if [ "${OUTSTANDING:-0}" -gt 10 ]; then
        echo "$LOG_PREFIX ALERT: $HOST has $OUTSTANDING outstanding requests"
        EXIT_CODE=1
    fi
done

echo "$LOG_PREFIX ===== Health Check End — Exit: $EXIT_CODE ====="
exit $EXIT_CODE
