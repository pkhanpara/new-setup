#!/bin/bash
# Run `ollama serve` as a LaunchAgent (starts at login, restarts if it dies)
# with a 256K context, 8-bit KV cache, and the API open on the LAN at :11434.
# The Ollama app runs its own server on the same port, so this quits it; don't
# reopen the app afterwards (the `ollama` CLI is fine). Pass a model name to
# pull it, e.g. ./setup-ollama-service.sh gemma4:26b-mlx
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
label=local.ollama.serve
plist=~/Library/LaunchAgents/$label.plist

[ -x /Applications/Ollama.app/Contents/Resources/ollama ] || {
  echo "Ollama.app not found (brew install --cask ollama-app)"; exit 1; }

osascript -e 'quit app "Ollama"' 2>/dev/null || true
for _ in $(seq 1 10); do lsof -nP -iTCP:11434 -sTCP:LISTEN >/dev/null || break; sleep 1; done

mkdir -p ~/Library/LaunchAgents ~/Library/Logs
sed "s#__HOME__#$HOME#g" "$here/$label.plist" > "$plist"
launchctl bootout "gui/$(id -u)/$label" 2>/dev/null || true
# bootout returns before the job is gone; bootstrap fails (error 5) until it is
for _ in $(seq 1 10); do launchctl print "gui/$(id -u)/$label" >/dev/null 2>&1 || break; sleep 1; done
launchctl bootstrap "gui/$(id -u)" "$plist"
echo "Installed $plist (logs: ~/Library/Logs/ollama-serve.log)"

for _ in $(seq 1 15); do curl -sf localhost:11434/api/version >/dev/null && break; sleep 1; done
curl -sf localhost:11434/api/version >/dev/null || {
  echo "Server didn't start; check ~/Library/Logs/ollama-serve.log"; exit 1; }
echo "Ollama is listening on :11434"

if [ $# -gt 0 ]; then ollama pull "$1"; fi
