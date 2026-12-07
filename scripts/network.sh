#!/bin/bash
# University Linux System Monitoring Dashboard
set -euo pipefail
export LC_ALL=C
umask 077
for cmd in hostname ip ss; do
    command -v "$cmd" >/dev/null 2>&1 || { echo "Missing command: $cmd. See README.md." >&2; exit 1; }
done
echo "=== NETWORK INFORMATION ==="
echo "Hostname:"
hostname
echo "Local IP Addresses:"
hostname -I
echo "Network Interfaces:"
ip addr show
echo "Active TCP/UDP sockets (not all listening ports):"
ss -tun
