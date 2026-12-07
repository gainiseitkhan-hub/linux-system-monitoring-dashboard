#!/bin/bash
# University Linux System Monitoring Dashboard
set -euo pipefail
export LC_ALL=C
umask 077
for cmd in date hostname uptime free df ps awk who mkdir mktemp mv rm dirname; do
    command -v "$cmd" >/dev/null 2>&1 || { echo "Missing command: $cmd. See README.md." >&2; exit 1; }
done
PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
mkdir -p "$PROJECT_DIR/reports"
REPORT_FILE="$PROJECT_DIR/reports/system_report.txt"
# Replace the previous report only after all commands succeed.
TEMP_FILE=$(mktemp "$PROJECT_DIR/reports/.report.XXXXXX")
trap 'rm -f -- "$TEMP_FILE"' EXIT
{
    echo "=== SYSTEM REPORT ==="
    echo "Date:"; date
    echo "Hostname:"; hostname
    echo "System Uptime:"; uptime
    echo "Memory Usage:"; free -h
    echo "Disk Usage:"; df -h
    echo "Top Processes:"; ps aux --sort=-%cpu | awk 'NR <= 6'
    echo "Logged-in Users:"; who
    echo "IP Addresses:"; hostname -I
} > "$TEMP_FILE"
mv -- "$TEMP_FILE" "$REPORT_FILE"
echo "System report generated successfully: $REPORT_FILE"
