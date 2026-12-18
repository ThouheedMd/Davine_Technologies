# Week 8: Monitoring, Logging & Observability

**DevOps Internship | Davine Technologies | Release Date: 31 August 2026**

## Objective

Understand what a system is doing and why: collect metrics with Prometheus and Node Exporter, visualise them in Grafana, read Linux logs, understand the ELK stack and set up alerts.

## Topics Covered

- Monitoring Fundamentals and Observability
- Prometheus, Grafana, Node Exporter
- Linux Logs
- ELK Stack: overview
- Metrics & Dashboards
- Alerts & Alerting
- Basic Troubleshooting

---

## Weekly Task

Everything is provisioned by [`Task/monitoring/`](Task/monitoring): `docker compose up -d`.

| # | Exercise | Where |
|---|----------|-------|
| 1 | Install Prometheus | `prom/prometheus` container (or native steps in `Task.txt`) |
| 2 | Install Grafana | `grafana/grafana` container |
| 3 | Prometheus as a Grafana data source | [`grafana/provisioning/datasources/prometheus.yml`](Task/monitoring/grafana/provisioning/datasources/prometheus.yml) |
| 4 | Install Node Exporter | `prom/node-exporter` container |
| 5 | Prometheus collects Node Exporter metrics | [`prometheus/prometheus.yml`](Task/monitoring/prometheus/prometheus.yml) |
| 6 | Monitor CPU, memory, disk, uptime | PromQL queries below |
| 7 | Basic Grafana dashboard | [`linux-server-overview.json`](Task/monitoring/grafana/dashboards/linux-server-overview.json) |
| 8 | Explore Linux log files | `Task/Task.txt` step 5 |
| 9 | Purpose of the ELK Stack | `Task/Report.pdf` |
| 10 | At least one alert | [`prometheus/alert.rules.yml`](Task/monitoring/prometheus/alert.rules.yml) |
| 11 | Short PDF report | [`Task/Report.pdf`](Task/Report.pdf) |

### PromQL Queries Used

| Metric | Query |
|--------|-------|
| CPU % | `100 - (avg by (instance) (rate(node_cpu_seconds_total{mode="idle"}[1m])) * 100)` |
| Memory % | `(1 - node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes) * 100` |
| Disk % | `(1 - node_filesystem_avail_bytes{mountpoint="/"} / node_filesystem_size_bytes{mountpoint="/"}) * 100` |
| Uptime | `time() - node_boot_time_seconds` |

### Alerts Configured

| Alert | Condition | For |
|-------|-----------|-----|
| `InstanceDown` | `up{job="node"} == 0` | 1m |
| `HighCPUUsage` | CPU > 80% | 1m |
| `HighMemoryUsage` | Memory > 85% | 2m |
| `LowDiskSpace` | Disk `/` > 85% | 5m |

---

## Hands-on Activity: Investigating Server Health

**Scenario:** As a DevOps Engineer, monitor a Linux server running a web application and investigate its health.

### Monitoring Flow

![Monitoring architecture](Activity/monitoring-architecture-diagram.png)

```
Linux Server -> Node Exporter -> Prometheus -> Grafana -> Alert
```

### Steps

1. Monitored the server during normal operation (baseline).
2. Generated a controlled CPU increase: `./cpu_stress.sh 2 300`.
3. Observed the rise in Prometheus and in the Grafana CPU panel.
4. Checked Linux logs and the process list (`journalctl -t cpu_stress`, `ps`).
5. The `HighCPUUsage` alert went Pending, then Firing.
6. Identified the cause, then restored normal operation with `./cpu_stress.sh stop`.
7. Documented the flow in [`Activity/Troubleshooting.md`](Activity/Troubleshooting.md).

### Implementation Summary

Monitored a Linux server with Node Exporter, Prometheus and Grafana, generated a controlled CPU spike and watched it appear in Prometheus and Grafana. The `HighCPUUsage` alert fired after one minute above 80%. The process list and system log identified the stress test as the cause; stopping it restored normal operation and the alert resolved.

---

## Metrics vs Logs vs Observability

| | Metrics | Logs | Observability |
|---|---------|------|---------------|
| What | Numbers over time (CPU %, requests/s) | Event records (errors, logins) | Ability to understand internal state from outputs (metrics + logs + traces) |
| Tool here | Prometheus + Grafana | `/var/log`, `journalctl`, ELK | All together |
| Answers | **What** is happening and **when** | **Why** it happened | Unknown problems, not just known ones |

## Files in This Folder

| File | Description |
|------|-------------|
| [`Task/Report.pdf`](Task/Report.pdf) | Weekly task PDF report |
| [`Task/Task.txt`](Task/Task.txt) | Docker Compose and native install steps, queries, log commands |
| [`Task/monitoring/`](Task/monitoring) | Compose stack, Prometheus config and alert rules, Grafana data source and dashboard |
| [`Activity/Activity.txt`](Activity/Activity.txt) | Activity steps and summary |
| [`Activity/Troubleshooting.md`](Activity/Troubleshooting.md) | Detection, investigation, resolution |
| [`Activity/scripts/cpu_stress.sh`](Activity/scripts/cpu_stress.sh) | Controlled CPU load (auto-stops) |
| [`Activity/scripts/investigate.sh`](Activity/scripts/investigate.sh) | Triage commands |
| [`Activity/monitoring-architecture-diagram.png`](Activity/monitoring-architecture-diagram.png) | Architecture diagram |

## Key Learnings

- Metrics show what and when; logs show why.
- A baseline makes abnormal behaviour easy to spot.
- `for:` in alert rules avoids noise from short spikes.
- Dashboards and alerts defined as files (provisioning) are repeatable and version controlled.
- Confirm recovery after a fix instead of assuming it worked.

## Challenges & Fixes

- *(Add any issue you faced, for example the Prometheus target showing DOWN fixed by using the service name `node-exporter:9100`, or Grafana port 3000 already in use.)*

---

**Previous:** [Week 7](../Week_7/README.md) | **Next:** [Week 9](../Week_9/README.md)
