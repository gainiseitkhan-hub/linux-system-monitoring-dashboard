# Linux System Monitoring Dashboard

A university team project for monitoring Linux systems using Bash on CentOS Stream in VirtualBox. Six shell scripts provide an interactive eight-option terminal dashboard.

## Quick start (CentOS)

```bash
sudo dnf install bash coreutils gawk procps-ng iproute util-linux hostname ncurses git python3
git clone https://github.com/gainiseitkhan-hub/linux-system-monitoring-dashboard.git
cd linux-system-monitoring-dashboard
bash scripts/dashboard.sh --check
./scripts/dashboard.sh
```

Run as a normal user, not with sudo. On CentOS 7 use yum instead of dnf. If the optional command last is unavailable, use dnf provides '*/last' to locate its package.

## Features

| Option | Function | Commands |
| --- | --- | --- |
| 1 | System resources | uptime, free, df, awk |
| 2 | Running processes and users | ps, who, last |
| 3 | Network information | hostname, ip, ss |
| 4 | Health check | df, free, awk, date |
| 5 | Generate system report | date, hostname, uptime, free, df, ps, who |
| 6 | View monitoring log | tail |
| 7 | View system report | cat |
| 8 | Exit | Bash exit |

## Architecture

The main dashboard uses a while loop and case statement to run individual modules.

```text
scripts/
  dashboard.sh
  resources.sh
  processes.sh
  network.sh
  health_check.sh
  generate_report.sh
tests/test_monitor.py
logs/.gitkeep
reports/.gitkeep
README.md
TESTING.md
```

## Health checks and limitations

- Disk usage is measured on the root filesystem; memory usage is used / total, rounded to a whole percentage.
- Values below 80% are OK; values at or above 80% generate a timestamped warning in logs/monitor.log.
- Invalid measurements produce errors rather than OK.
- CPU load averages (1, 5, 15 minutes) are not CPU utilization percentages.
- The report is a snapshot, saved to reports/system_report.txt and replaced only after successful collection.
- Monitoring is on demand, not continuous. No processes are terminated or modified.
- Empty login or socket lists can be valid; ss -tun does not show every listening port.
- Runtime logs and reports are excluded from Git because they may contain system identifiers.

## Testing

```bash
python3 tests/test_monitor.py
python3 tests/test_monitor.py --live
```

The first command runs syntax and synthetic threshold tests. The second also exercises live Linux commands, report generation and the interactive dashboard. See [TESTING.md](TESTING.md) for the recorded verification results. Never fill real memory or disk to test warning thresholds.

## Team responsibilities

| Role | Module |
| --- | --- |
| Person 1 | System resources |
| Person 2 | Processes, users and network |
| Person 3 | Health checks, reporting and dashboard integration |

Team members should add their actual names and record their own contributions in Git.

## Demonstration

Launch the dashboard in CentOS, show options 1–4, generate a report (5), open it (7), inspect the log (6), and exit (8).

GitHub hosts the source code and documentation; the dashboard runs in a Linux terminal, not GitHub Pages.

## References

- [CentOS Stream](https://www.centos.org/centos10/)
- [GitHub documentation](https://docs.github.com/)
