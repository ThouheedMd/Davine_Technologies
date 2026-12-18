# High CPU Incident: Troubleshooting Flow

## 1. Normal Operation (baseline)

| Metric | Value |
|--------|-------|
| CPU usage | about 2-5% |
| Memory usage | stable |
| Load average | below 1 |
| Alert state | `HighCPUUsage`: Inactive |

*(Replace with the real numbers from your "Before" screenshot.)*

## 2. Trigger

A controlled CPU load was started:

```bash
./cpu_stress.sh 2 300      # logged to the system log with tag cpu_stress
```

## 3. Detection

| Tool | What was observed |
|------|-------------------|
| Prometheus | CPU query rose above 80% within about 30 seconds |
| Grafana | "CPU Usage (%)" panel turned red; load average increased |
| Alert | `HighCPUUsage` went **Inactive -> Pending -> Firing** after 1 minute above 80% |

## 4. Investigation

```bash
ps -eo pid,user,%cpu,cmd --sort=-%cpu | head -5
journalctl -t cpu_stress --no-pager -n 10
```

- `ps` showed the busiest processes were `bash -c while :; do :; done` using close to 100% CPU each.
- The system log showed `CPU stress started: 2 worker(s) for 300s (controlled test)`, giving the exact start time.
- Memory and disk were normal, so the problem was CPU only.

## 5. Root Cause

The busy-loop workers started by `cpu_stress.sh`. In a real incident this step would identify a runaway process, an infinite loop, a traffic spike or a bad deployment.

## 6. Resolution

```bash
./cpu_stress.sh stop
```

CPU dropped back to the baseline within one scrape interval, and the alert returned to **Inactive** (Resolved).

## 7. Lessons Learned

- Monitor continuously, because a baseline makes abnormal behaviour obvious.
- Metrics tell you **what** happened and **when**; logs and the process list tell you **why**.
- Use `for:` in alert rules to avoid alerting on short spikes.
- Confirm recovery in the dashboard after the fix, not just that the command ran.
