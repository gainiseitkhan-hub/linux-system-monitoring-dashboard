#!/bin/bash
# University Linux System Monitoring Dashboard
set -euo pipefail
export LC_ALL=C
umask 077
for cmd in dirname; do
    command -v "$cmd" >/dev/null 2>&1 || { echo "Missing command: $cmd. See README.md." >&2; exit 1; }
done
PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
check_dependencies() {
    local missing=0 cmd
    for cmd in bash uptime free df awk ps who hostname ip ss date mkdir touch dirname mktemp mv rm cat tail; do
        if ! command -v "$cmd" >/dev/null 2>&1; then
            echo "Missing: $cmd"; missing=1
        fi
    done
    if ! command -v last >/dev/null 2>&1; then
        echo "Optional command missing: last (login history unavailable)."
    fi
    if (( missing )); then
        echo "Install dependencies using the CentOS instructions in README.md."
        return 1
    fi
    echo "Required dependencies: OK"
}
if [[ "${1:-}" == "--check" ]]; then
    check_dependencies
    exit $?
fi
if [[ -n "${1:-}" ]]; then
    echo "Usage: $0 [--check]" >&2; exit 1
fi
check_dependencies
run_script() {
    if ! bash "$PROJECT_DIR/scripts/$1"; then
        echo "Action failed. Read the error above; correct it before continuing."
    fi
}
while true; do
    if [[ -t 1 && -n "${TERM:-}" ]] && command -v clear >/dev/null 2>&1; then clear || true; fi
    cat <<'MENU'
========================================
         LINUX SYSTEM MONITOR
========================================
1. System Resources
2. Running Processes and Users
3. Network Information
4. System Health Check
5. Generate System Report
6. View Monitoring Log
7. View System Report
8. Exit
MENU
    if ! read -r -p "Choose an option: " choice; then echo; break; fi
    case "$choice" in
        1) run_script resources.sh ;;
        2) run_script processes.sh ;;
        3) run_script network.sh ;;
        4) run_script health_check.sh ;;
        5) run_script generate_report.sh ;;
        6)
            if [[ -s "$PROJECT_DIR/logs/monitor.log" ]]; then
                tail -n 100 "$PROJECT_DIR/logs/monitor.log" || echo "Cannot read log."
            else
                echo "No warnings recorded. This does not prove system health."
            fi ;;
        7)
            if [[ -f "$PROJECT_DIR/reports/system_report.txt" ]]; then
                cat "$PROJECT_DIR/reports/system_report.txt" || echo "Cannot read report."
            else
                echo "No report yet. Choose option 5 first."
            fi ;;
        8) echo "Exiting System Monitor."; exit 0 ;;
        *) echo "Invalid option. Choose 1-8." ;;
    esac
    read -r -p "Press Enter to continue..." unused || break
done
