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
