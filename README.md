# Linux Monitoring Scripts

> Production-grade Bash scripts for infrastructure health monitoring.
> Built for RHEL 8, tested on Apigee Edge OPDK environments.

---

## Scripts

| Script | Purpose | Schedule |
|---|---|---|
| `scripts/cassandra/cassandra_health.sh` | nodetool status, tpstats, heap check | Every 5 min |
| `scripts/zookeeper/zk_health.sh` | ZooKeeper ruok/stat/mntr checks | Every 5 min |
| `scripts/system/disk_alert.sh` | Disk usage threshold alerting | Every 10 min |

---

## Quick Start

```bash
git clone https://github.com/rakeshp-Devops/linux-monitoring-scripts
cd linux-monitoring-scripts
chmod +x scripts/**/*.sh

# Deploy cron jobs
crontab -e
# Add:
# */5 * * * * /path/to/scripts/cassandra/cassandra_health.sh >> /var/log/cassandra_health.log 2>&1
# */5 * * * * /path/to/scripts/zookeeper/zk_health.sh >> /var/log/zk_health.log 2>&1
```

---

## Logrotate Setup

```bash
sudo cp logrotate/monitoring-scripts /etc/logrotate.d/
```

---

## Requirements

- RHEL 8 / Ubuntu 20.04+
- Bash 4+
- `nodetool` in PATH (for Cassandra scripts)
- `nc` (netcat) installed (for ZooKeeper scripts)

---

*Maintained by Rakesh Gowda — [GitHub](https://github.com/rakeshp-Devops)*
