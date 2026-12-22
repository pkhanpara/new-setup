New Setups
==========================

For Ubuntu machines


For Windows machines (coming soon..)

Claude Code status line
--------------------------

`claude/statusline-command.sh` is a two-line status line:

```
📁 repo  🌿 branch  🧠 ▓▓░░░░░░░░ 15% 60k/1M  ⚡ 92 tok/s
🤖 Opus 5.5 · low 💭  ⏱ 5h 40% →19:20  📅 wk 15% →Wed 15:00
```

Context and plan limits turn green, yellow (50%+) or red (80%+). Install with
`claude/setup-statusline.sh` (needs `jq`); it symlinks the script into `~/.claude`
and sets `statusLine` in `~/.claude/settings.json`.

Ollama service (macOS)
--------------------------

`ollama/setup-ollama-service.sh [model]` installs `ollama/local.ollama.serve.plist`
as a LaunchAgent: `ollama serve` starts at login, restarts if it dies, and listens
on `0.0.0.0:11434` (no auth: anyone on the LAN can use it) with a 256K context,
8-bit KV cache and one request at a time. It quits the Ollama app, which would
otherwise hold the same port. `mac-setup.sh` runs it with `gemma4:26b-mlx`, the
Gemma 4 MoE model (~4B active params), which on a 48 GB M5 Pro processed prompts
~7x faster than the 31B dense model and stayed around 20-23 GB at 112K context.

Clients use the OpenAI-compatible API at `http://<mac-ip>:11434/v1` with any API key.
