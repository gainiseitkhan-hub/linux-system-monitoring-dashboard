#!/bin/bash
# University Linux System Monitoring Dashboard
set -euo pipefail
export LC_ALL=C
umask 077
for cmd in df free awk date mkdir touch dirname; do
    command -v "$cmd" >/dev/null 2>&1 || { echo "Missing command: $cmd. See README.md." >&2; exit 1; }
done
PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
mkdir -p "$PROJECT_DIR/logs"
LOG_FILE="$PROJECT_DIR/logs/monitor.log"
touch "$LOG_FILE"
echo "=== SYSTEM HEALTH CHECK (threshold: 80%) ==="
DISK_USAGE=$(df -P / | awk 'NR == 2 {gsub(/%/, "", $5); print $5}')
MEMORY_USAGE=$(free | awk '/^Mem:/ && $2 > 0 {printf "%.0f", $3 / $2 * 100}')
# Never interpret missing or malformed measurements as OK.
for value in "$DISK_USAGE" "$MEMORY_USAGE"; do
    if [[ ! "$value" =~ ^[0-9]+$ ]] || (( 10#$value > 100 )); then
        echo "ERROR: invalid disk or memory measurement." >&2
        exit 1
    fi
done
check_usage() {
    local label="$1" usage="$2"
    if (( 10#$usage >= 80 )); then
        echo "$label Status: WARNING ($usage%)"
        printf '%s - WARNING: %s usage is %s%%
' "$(date '+%Y-%m-%d %H:%M:%S %z')" "$label" "$usage" >> "$LOG_FILE"
    else
        echo "$label Status: OK ($usage%)"
    fi
}
check_usage Disk "$DISK_USAGE"
check_usage Memory "$MEMORY_USAGE"
