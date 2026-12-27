#!/bin/bash
# Raise the GPU's wired-memory limit now and at every boot (LaunchDaemon).
#   ./setup-gpu-limit.sh [limit-mb]   default: 42000 (for a 48 GB Mac)
# Leave at least ~6 GB for macOS. Undo: sudo launchctl bootout
# system/local.iogpu-wired-limit; sudo rm /Library/LaunchDaemons/local.iogpu-wired-limit.plist
# and reboot (or sudo sysctl iogpu.wired_limit_mb=0).
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
limit=${1:-42000}
label=local.iogpu-wired-limit
plist=/Library/LaunchDaemons/$label.plist

tmp=$(mktemp)
sed "s#__LIMIT_MB__#$limit#g" "$here/$label.plist" > "$tmp"
sudo install -m 644 -o root -g wheel "$tmp" "$plist"
rm -f "$tmp"
sudo launchctl bootout "system/$label" 2>/dev/null || true
for _ in $(seq 1 10); do sudo launchctl print "system/$label" >/dev/null 2>&1 || break; sleep 1; done
sudo launchctl bootstrap system "$plist"
sleep 1
echo "Installed $plist; now $(sysctl iogpu.wired_limit_mb)"
