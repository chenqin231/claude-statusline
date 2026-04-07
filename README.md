# claude-statusline

A rainbow-colored two-line status bar for [Claude Code](https://docs.anthropic.com/en/docs/claude-code).

```
Model: Opus 4.6 | Ctx: 12% | Cost: $0.19 | Git: ● master | CWD: ~/myproject
Session: a1b2c3d4 | Rate: 5h:8% 7d:2% | Ver: 1.0.71
```

<img width="1235" height="439" alt="image" src="https://github.com/user-attachments/assets/148d3ca2-2cc2-4ac8-87e4-68cf8f5a86a3" />


Each field has its own color from a rainbow palette (256-color ANSI), making it easy to scan at a glance.

## Features

**Line 1** — essentials at a glance:

| Field | Description | Color |
|-------|-------------|-------|
| **Model** | Current Claude model name | Red → Orange |
| **Ctx** | Context window usage % | Gold → Yellow |
| **Cost** | Estimated session cost (cumulative tokens) | Green → Lime |
| **Git** | Branch with status icon (see below) | Cyan → Sky |
| **CWD** | Current working directory (`$HOME` → `~`) | Blue → Purple |

**Line 2** — contextual details (fields auto-hide when not applicable):

| Field | Description | Color |
|-------|-------------|-------|
| **Session** | Session name or ID | Magenta → Pink |
| **Style** | Output style (hidden when "default") | Orange → Gold |
| **Vim** | Vim mode | Lime → Green |
| **Agent** | Active agent name | Sky → Cyan |
| **Worktree** | Worktree name and branch | Purple → Blue |
| **Rate** | Rate limit usage (5h / 7d) | Yellow → Orange |
| **Ver** | Claude Code version | Pink → Magenta |

### Git status icons

| Icon | Meaning |
|------|---------|
| `●` | Trunk branch (`main` / `master`) |
| `◎` | Feature branch |
| `○` | Detached HEAD |
| `None` | Not a git repository |

## Requirements

- **bash** (4.0+)
- **jq** — JSON processor
- **git** — optional, for branch display

## Installation

### Quick install

```bash
git clone https://github.com/chenqin231/claude-statusline.git
cd claude-statusline
bash install.sh
```

### Manual install

1. Copy the script:

```bash
cp statusline.sh ~/.claude/statusline-command.sh
chmod +x ~/.claude/statusline-command.sh
```

2. Add to `~/.claude/settings.json`:

```json
{
  "statusLine": {
    "type": "command",
    "command": "bash ~/.claude/statusline-command.sh",
    "padding": 0
  }
}
```

3. Restart Claude Code.

## Uninstall

```bash
bash uninstall.sh
```

## Customization

Edit `~/.claude/statusline-command.sh` to customize:

- **Add/remove fields** — comment out or add `add_field` lines
- **Change colors** — swap any 256-color code (`\033[38;5;Nm`)
- **Change separators** — modify the `sep` variable (default: ` | `)
- **Change git icons** — edit the `case` block for `main|master`, feature, or detached

### Available 256-color values

```
RED=196  ORANGE=208  GOLD=220  YELLOW=226
LIME=118 GREEN=46   CYAN=51   SKY=75
BLUE=33  PURPLE=141 MAGENTA=201 PINK=213
```

Full palette: run `for i in {0..255}; do printf "\033[38;5;${i}m%3d " $i; done`

## See also

### ccstatusline

[ccstatusline](https://github.com/sirmalloc/ccstatusline) is a feature-rich Node.js status line for Claude Code built with React (ink). If you prefer a Node.js-based solution with a TUI configuration interface, check it out:

```bash
npm install -g ccstatusline
```

Then set in `~/.claude/settings.json`:

```json
{
  "statusLine": {
    "type": "command",
    "command": "ccstatusline",
    "padding": 0
  }
}
```

## Acknowledgments

Inspired by [ccstatusline](https://github.com/sirmalloc/ccstatusline) by [@sirmalloc](https://github.com/sirmalloc).

## License

MIT
