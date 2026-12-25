# SAVE YOUR TOKEN (`osmiskill`)

84-line Markdown Agent Skill for token optimization, context-window hygiene, and file-backed planning across **Antigravity / OsmiCLI**, **Claude Code**, **Codex CLI**, **OpenCode**, and **Cursor**.

- Live site & prompt auditor: https://osmiskill.vercel.app
- Raw skill: https://osmiskill.vercel.app/SKILL.md
- SHA-256 (`SKILL.md`): `e856290e5cf6dcbb83fa9bfd4584327c9eb6e087f6d1a70a93e8e898442a5f00`
- Zero dependencies · Zero telemetry · MIT License

## One-line install (macOS / Linux / Termux)

```sh
# Interactive picker (Antigravity / Claude / Codex / OpenCode / Cursor / All)
curl -fsSL https://osmiskill.vercel.app/install.sh | sh

# Or target a specific agent directly:
curl -fsSL https://osmiskill.vercel.app/install.sh | sh -s -- antigravity
curl -fsSL https://osmiskill.vercel.app/install.sh | sh -s -- claude
curl -fsSL https://osmiskill.vercel.app/install.sh | sh -s -- codex
curl -fsSL https://osmiskill.vercel.app/install.sh | sh -s -- all
```

## Windows PowerShell

```powershell
$env:OSMI_AGENT="claude"; irm https://osmiskill.vercel.app/install.ps1 | iex
```

## Modes
- `eco` — balanced token discipline & concise diffs (default)
- `eco:strict` — telegraphic bullets, mandatory line-range reads, max 25-line shell previews
- `eco:audit` — audit current repo for ghost-token leaks (`CLAUDE.md`, idle MCPs, verbose test commands)

## License
MIT
