#!/bin/bash
# University Linux System Monitoring Dashboard
set -euo pipefail
export LC_ALL=C
umask 077
for cmd in uptime free df awk; do
    command -v "$cmd" >/dev/null 2>&1 || { echo "Missing command: $cmd. See README.md." >&2; exit 1; }
done
echo "=== SYSTEM RESOURCES ==="
echo "System Uptime:"
uptime
echo "Memory Usage:"
free -h
echo "Disk Usage:"
df -h
echo "CPU Load (1, 5, 15 minutes; not CPU percentage):"
uptime | awk -F 'load average:' '{print $2}'
