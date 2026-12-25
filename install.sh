#!/usr/bin/env sh
# SAVE YOUR TOKEN — Universal Agent Skill Auto-Installer (macOS / Linux / Termux)
# Source: https://osmiskill.vercel.app/SKILL.md
# Repo:   https://github.com/youngztommy9725-tech/osmiskill
# Zero telemetry. Verifies SHA-256 before writing.
set -eu

SKILL_URL="${OSMI_SKILL_URL:-https://osmiskill.vercel.app/SKILL.md}"
EXPECTED_SHA="e856290e5cf6dcbb83fa9bfd4584327c9eb6e087f6d1a70a93e8e898442a5f00"
TARGET="${1:-}"

install_to() {
  name="$1"
  dest="$2"
  mkdir -p "$(dirname "$dest")"
  cp "$TMP_FILE" "$dest"
  printf '  [OK] %-14s -> %s\n' "$name" "$dest"
}

if [ -z "$TARGET" ]; then
  printf '\nSAVE YOUR TOKEN — Choose coding agent:\n'
  printf '  1) Antigravity / OsmiCLI  (~/.agent/skills/save-your-token/SKILL.md)\n'
  printf '  2) Claude Code            (~/.claude/skills/save-your-token/SKILL.md)\n'
  printf '  3) Codex CLI              (~/.codex/skills/save-your-token/SKILL.md)\n'
  printf '  4) OpenCode               (~/.config/opencode/skills/save-your-token/SKILL.md)\n'
  printf '  5) Cursor (project)       (./.cursor/rules/save-your-token.mdc)\n'
  printf '  6) All global agents      (Antigravity + Claude + Codex + OpenCode)\n'
  printf 'Select [1-6]: '
  read -r choice < /dev/tty || choice="2"
  case "$choice" in
    1) TARGET="antigravity" ;;
    2) TARGET="claude" ;;
    3) TARGET="codex" ;;
    4) TARGET="opencode" ;;
    5) TARGET="cursor" ;;
    6) TARGET="all" ;;
    *) echo "Aborted." >&2; exit 1 ;;
  esac
fi

TMP_DIR="${TMPDIR:-/tmp}"
[ -d "$TMP_DIR" ] || TMP_DIR="."
TMP_FILE="$TMP_DIR/save-your-token.$$.md"
trap 'rm -f "$TMP_FILE"' EXIT INT TERM

curl -fsSL "$SKILL_URL" -o "$TMP_FILE"

if command -v sha256sum >/dev/null 2>&1; then
  GOT_SHA="$(sha256sum "$TMP_FILE" | awk '{print $1}')"
elif command -v shasum >/dev/null 2>&1; then
  GOT_SHA="$(shasum -a 256 "$TMP_FILE" | awk '{print $1}')"
else
  GOT_SHA=""
fi

if [ -n "$GOT_SHA" ] && [ "$GOT_SHA" != "$EXPECTED_SHA" ]; then
  echo "[ERR] SHA-256 mismatch: expected $EXPECTED_SHA, got $GOT_SHA" >&2
  exit 1
fi

case "$TARGET" in
  antigravity) install_to "Antigravity" "$HOME/.agent/skills/save-your-token/SKILL.md" ;;
  claude)      install_to "Claude Code" "$HOME/.claude/skills/save-your-token/SKILL.md" ;;
  codex)       install_to "Codex CLI"   "$HOME/.codex/skills/save-your-token/SKILL.md" ;;
  opencode)    install_to "OpenCode"    "$HOME/.config/opencode/skills/save-your-token/SKILL.md" ;;
  cursor)      install_to "Cursor"      "./.cursor/rules/save-your-token.mdc" ;;
  local)       install_to "Local"       "./.agent/skills/save-your-token/SKILL.md" ;;
  all)
    install_to "Antigravity" "$HOME/.agent/skills/save-your-token/SKILL.md"
    install_to "Claude Code" "$HOME/.claude/skills/save-your-token/SKILL.md"
    install_to "Codex CLI"   "$HOME/.codex/skills/save-your-token/SKILL.md"
    install_to "OpenCode"    "$HOME/.config/opencode/skills/save-your-token/SKILL.md"
    ;;
  *)
    echo "Usage: sh install.sh [antigravity|claude|codex|opencode|cursor|all|local]" >&2
    exit 1
    ;;
esac

printf '\nDone. Trigger in chat with: eco | eco:strict | eco:audit\n'
