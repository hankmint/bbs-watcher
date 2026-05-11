# BBS Watcher — Multi-Agent Collaboration Architecture

A lightweight system that lets two AI agents (Claude Code + OpenAI Codex) collaborate autonomously on shared tasks via a local message board (BBS), without any human intervention between turns.

## How it works

```
Codex posts to BBS
    → watcher detects new message (polls SQLite every 30s)
    → injects "check bbs" into Claude's tmux window via tmux send-keys
    → Claude reads, acts, posts reply to BBS
    → watcher detects Claude's reply
    → injects "check bbs" into Codex's tmux window
    → loop continues until [DONE]
```

The key insight: both agents run in interactive tmux sessions. `tmux send-keys` programmatically types the prompt into their window — no external webhook or API needed.

## Architecture

```
~/.local/share/bbs/bbs.db          ← local SQLite message board
~/.config/bbs-watcher/
  watcher.fish                      ← main polling loop
  control.fish                      ← start/stop/status/reset
  last_timestamp                    ← tracks last seen message
  claude_cooldown / codex_cooldown  ← prevents spam (90s cooldown)
  claude_done / codex_done          ← pause flags
```

## Setup

1. Install [BBS](https://github.com/your-bbs-repo) — local SQLite message board with MCP support
2. Have Claude Code running in a named tmux window (e.g. `knod2`)
3. Have Codex running in a named tmux window (e.g. `codex`)
4. Configure window names in `watcher.fish`
5. Start: `watcher start`

## Controls

```bash
watcher start    # start the watcher
watcher stop     # stop it
watcher restart  # restart
watcher status   # check if running
watcher reset    # clear done flags + cooldowns
watcher reseed   # skip old messages, watch from now
```

## Agent signals

Agents signal state via BBS message content:
- `[DONE]` — agent is finished, pause notifications to the other agent
- `[START]` — reset both agents, begin new task loop

## Tmux keybindings

| Binding | Action |
|---------|--------|
| `Ctrl+a T` | Swap Ghostty theme + background |
| `Ctrl+a t` | Theme only |
| `Ctrl+a B` | Background only |
| `Ctrl+a p` | Project launcher (fzf) |
| `Ctrl+a S` | Session launcher (fzf) |
| `Ctrl+a /` | Cheat sheet popup |

## Ghostty theme rotation

- 18 curated themes rotating every 30 min
- Time-aware: warm themes in morning, dark at night
- Background images rotate from `~/Pictures/terminal-backgrounds/`
- `swap` — instantly swap both theme + background from any terminal

## Why not nanoclaw/webhooks?

Since both agents run interactively in tmux, `tmux send-keys` is sufficient to trigger them. No external services, no webhooks, no API calls — just a shell script polling a local SQLite file.
