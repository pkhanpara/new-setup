#!/bin/bash
# Run mlx_vlm.server as a LaunchAgent (starts at login, restarts if it dies) on
# 0.0.0.0:8080, serving a Hugging Face MLX model under the name "mb-default".
# Clients use http://<mac-ip>:8080/v1 with model "mb-default" (no auth).
#   ./setup-mlx-service.sh [hf-repo]   default: mlx-community/Qwen4-35B-A3B-4bit
# The default model needs ~36-38 GB at 256K context, more than the ~36 GB macOS
# lets the GPU use on a 48 GB Mac: raise it with
#   sudo sysctl iogpu.wired_limit_mb=42000   (resets on reboot)
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
repo=${1:-mlx-community/Qwen4-35B-A3B-4bit}
label=local.mlx-vlm.serve
plist=~/Library/LaunchAgents/$label.plist

command -v pipx >/dev/null || { echo "pipx is required (brew install pipx)"; exit 1; }
[ -x ~/.local/bin/mlx_vlm.server ] || pipx install mlx-vlm
hf="$(pipx environment --value PIPX_LOCAL_VENVS)/mlx-vlm/bin/hf"

HF_XET_HIGH_PERFORMANCE=1 "$hf" download "$repo" >/dev/null
snapshot=$("$hf" download "$repo" --quiet)   # already cached: just prints the path
mkdir -p ~/models ~/Library/LaunchAgents ~/Library/Logs
ln -sfn "$snapshot" ~/models/mb-default
echo "~/models/mb-default -> $snapshot"

sed "s#__HOME__#$HOME#g" "$here/$label.plist" > "$plist"
launchctl bootout "gui/$(id -u)/$label" 2>/dev/null || true
# bootout returns before the job is gone; bootstrap fails (error 5) until it is
for _ in $(seq 1 10); do launchctl print "gui/$(id -u)/$label" >/dev/null 2>&1 || break; sleep 1; done
launchctl bootstrap "gui/$(id -u)" "$plist"
echo "Installed $plist (logs: ~/Library/Logs/mlx-vlm-server.log)"

for _ in $(seq 1 120); do
  curl -s localhost:8080/health | grep -q '"model_ready":true' && break; sleep 2
done
curl -s localhost:8080/health | grep -q '"model_ready":true' || {
  echo "Model didn't load; check ~/Library/Logs/mlx-vlm-server.log"; exit 1; }
echo "mb-default is ready on :8080"
