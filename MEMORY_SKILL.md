---
name: osmi-memory
description: >-
  Local-first persistent chat and project memory protocol for coding agents
  (Antigravity, Claude Code, Codex, OpenCode, Cursor). Use to retain project
  context across sessions and /compact resets, record failed debugging attempts
  so they are never repeated, and enforce strict secret/PII hygiene.
---

# OSMI MEMORY (MEMORIES SKILLS)

Keep durable, searchable, zero-database long-term memory across sessions and
`/compact` resets using compact local Markdown files.

## Modes
- **Default (`mem`)**: Auto-recall at session start, record durable facts at
  phase boundaries, prevent repeating failed fixes.
- **Search (`mem:search <query>`)**: Search memory files with `rg -n` for exact
  decisions, bugs, or conventions without loading full history.
- **Prune (`mem:prune`)**: Consolidate duplicates, mark outdated rules
  `SUPERSEDED (YYYY-MM-DD)`, and trim files back under line caps.

---

## 1. Three-File Local Memory Layout
Store memory in plain UTF-8 Markdown at repo root (or workspace root), never
requiring external vector databases:
- **`MEMORY.md`** (<60 lines): Stable user preferences, stack conventions,
  architecture choices (with reason + `YYYY-MM-DD`), and key file paths.
- **`PROJECT_STATE.md`** (<40 lines): Live status, verified completed work,
  open blockers, and single concrete next step (survives `/clear` & `/compact`).
- **`MISTAKES.md`** (<60 lines): Failed approaches, root causes, and verified
  fixes (`Symptom -> Failed Attempt -> Root Cause -> Working Fix`).

## 2. Session Start Recall Protocol
- Before asking the user to re-explain a project, read `PROJECT_STATE.md` and
  `MEMORY.md` (first 60 lines only).
- Before debugging a recurring or non-trivial error, search `MISTAKES.md`
  (`rg -n`) so you never retry an approach that already failed.
- Treat code and git history as ground truth: if a memory note contradicts the
  current codebase, verify from code and update the note immediately.

## 3. Anti-Repeat-Bug & Decision Logging
- When an approach fails, log a 1-line entry in `MISTAKES.md` before pivoting:
  `- [YYYY-MM-DD] <area>: tried <X> -> failed (<exact error>); fix: <Y>.`
- When an architectural or tool decision is made, log date + choice + reason +
  rejected option in `MEMORY.md`. Mark replaced entries `SUPERSEDED` rather
  than leaving conflicting rules.
- Never log transient steps, raw terminal dumps, or unverified tool output.

## 4. Safe Atomic Updates & Compaction Hygiene
- Update `PROJECT_STATE.md` at every major milestone and **before** `/compact`
  or switching models so the next session resumes with zero context loss.
- Write updates cleanly (replace stale sections instead of blindly appending
  forever) so auto-loaded memory stays under budget and avoids ghost tokens.
- Keep each entry atomic, concrete, and dated (`YYYY-MM-DD`).

## 5. Strict Privacy & Secret Guard
- **NEVER** write secrets or credentials into any memory file: API keys, PATs,
  OAuth tokens, `.env` values, private keys, cookies, or passwords.
- **NEVER** log personal data (emails, phone numbers, IDs) unless explicitly
  required and redacted/masked.
- If a secret appears in chat or tool output, do not echo or store it; remind
  the user to rotate it.

---

## Quick Checklist
1. Did I check `PROJECT_STATE.md` / `MEMORY.md` before asking repeat questions?
2. Did I check `MISTAKES.md` before retrying a fix?
3. Are all memory files under their line caps (<60 / <40 lines)?
4. Are zero secrets or PII written into any memory file?
5. Is `PROJECT_STATE.md` updated before ending or compacting the session?
