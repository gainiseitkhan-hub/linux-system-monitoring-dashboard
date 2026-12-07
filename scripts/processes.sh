#!/bin/bash
# University Linux System Monitoring Dashboard
set -euo pipefail
export LC_ALL=C
umask 077
for cmd in ps awk who; do
    command -v "$cmd" >/dev/null 2>&1 || { echo "Missing command: $cmd. See README.md." >&2; exit 1; }
done
echo "=== PROCESS MONITOR ==="
echo "Top Processes by CPU Usage (header + five rows):"
# awk consumes all input, avoiding SIGPIPE with pipefail.
ps aux --sort=-%cpu | awk 'NR <= 6'
echo "Currently Logged-in Users (empty output is possible):"
who
echo "Recent Login History:"
if command -v last >/dev/null 2>&1; then
    last -n 5
else
    echo "Login history unavailable: last is not installed. See README.md."
fi
