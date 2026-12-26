#!/usr/bin/env sh
# OSMI SKILLS — Universal Auto-Installer (TOKENS SKILLS + MEMORIES SKILLS)
# Usage: sh install.sh [antigravity|claude|codex|opencode|cursor|all] [tokens|memories|both]
# Zero telemetry. Verifies SHA-256 before writing.
set -eu

BASE_URL="${OSMI_BASE_URL:-https://osmiskill.vercel.app}"
TOKENS_SHA="e856290e5cf6dcbb83fa9bfd4584327c9eb6e087f6d1a70a93e8e898442a5f00"
MEMORIES_SHA="b5f9a7fce1606e255988b14c753edd8c4789c54529003df3411ea918db0de547"

TARGET="${1:-claude}"
PACK="${2:-tokens}"

TMP_DIR="${TMPDIR:-/tmp}"
[ -d "$TMP_DIR" ] || TMP_DIR="."
TMP_FILE="$TMP_DIR/osmi-skill.$$.md"
trap 'rm -f "$TMP_FILE"' EXIT INT TERM

verify_sha() {
  file="$1"
  expected="$2"
  if command -v sha256sum >/dev/null 2>&1; then
    got="$(sha256sum "$file" | awk '{print $1}')"
  elif command -v shasum >/dev/null 2>&1; then
    got="$(shasum -a 256 "$file" | awk '{print $1}')"
  else
    got=""
  fi
  if [ -n "$got" ] && [ "$got" != "$expected" ]; then
    echo "[ERR] SHA-256 mismatch: expected $expected, got $got" >&2
    exit 1
  fi
}

copy_one() {
  label="$1"
  dest="$2"
  mkdir -p "$(dirname "$dest")"
  cp "$TMP_FILE" "$dest"
  printf '  [OK] %-22s -> %s\n' "$label" "$dest"
}

install_pack() {
  slug="$1"
  remote="$2"
  sha="$3"
  curl -fsSL "$BASE_URL/$remote" -o "$TMP_FILE"
  verify_sha "$TMP_FILE" "$sha"
  case "$TARGET" in
    antigravity) copy_one "Antigravity ($slug)" "$HOME/.agent/skills/$slug/SKILL.md" ;;
    claude)      copy_one "Claude Code ($slug)" "$HOME/.claude/skills/$slug/SKILL.md" ;;
    codex)       copy_one "Codex CLI ($slug)"   "$HOME/.codex/skills/$slug/SKILL.md" ;;
    opencode)    copy_one "OpenCode ($slug)"    "$HOME/.config/opencode/skills/$slug/SKILL.md" ;;
    cursor)      copy_one "Cursor ($slug)"      "./.cursor/rules/$slug.mdc" ;;
    local)       copy_one "Local ($slug)"       "./.agent/skills/$slug/SKILL.md" ;;
    all)
      copy_one "Antigravity ($slug)" "$HOME/.agent/skills/$slug/SKILL.md"
      copy_one "Claude Code ($slug)" "$HOME/.claude/skills/$slug/SKILL.md"
      copy_one "Codex CLI ($slug)"   "$HOME/.codex/skills/$slug/SKILL.md"
      copy_one "OpenCode ($slug)"    "$HOME/.config/opencode/skills/$slug/SKILL.md"
      ;;
    *)
      echo "Usage: sh install.sh [antigravity|claude|codex|opencode|cursor|all|local] [tokens|memories|both]" >&2
      exit 1
      ;;
  esac
}

case "$PACK" in
  tokens)   install_pack "save-your-token" "SKILL.md" "$TOKENS_SHA" ;;
  memories) install_pack "osmi-memory" "MEMORY_SKILL.md" "$MEMORIES_SHA" ;;
  both)
    install_pack "save-your-token" "SKILL.md" "$TOKENS_SHA"
    install_pack "osmi-memory" "MEMORY_SKILL.md" "$MEMORIES_SHA"
    ;;
  *)
    echo "Unknown pack: $PACK (expected: tokens|memories|both)" >&2
    exit 1
    ;;
esac

printf '\nDone. Triggers: eco | eco:strict | eco:audit | mem | mem:search | mem:prune\n'
