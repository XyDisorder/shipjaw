#!/usr/bin/env bash
# Shipjaw SessionStart hook (plugin installs only).
# Prints a few factual lines of context when — and only when — the session
# opens inside a Shipjaw project (documentation/INDEX.md + knowledge-base/).
# Silent everywhere else: zero tokens outside Shipjaw repos.
# Never fails the session: any problem → exit 0 with no output.
set -u

ROOT="${CLAUDE_PROJECT_DIR:-$PWD}"
DOC="$ROOT/documentation"
[[ -f "$DOC/INDEX.md" && -d "$DOC/knowledge-base" ]] || exit 0

echo "This repository is a Shipjaw project (documentation/INDEX.md + knowledge-base/ present)."
echo "For feature, fix, refactor or next-phase work, use the shipjaw-ask skill: read documentation/INDEX.md first, then at most 1–2 docs it points to — do not re-bootstrap or rescan the whole repo."
[[ -f "$DOC/handoff.md" ]] && echo "documentation/handoff.md holds the last session's handoff — read it after INDEX.md when resuming."

# Stale handoff: decisions recorded after the last handoff write (real
# catch: a project's owner answered the handoff's open questions in
# decisions.md, handoff kept asking them). git-only; silent without git.
if [[ -f "$DOC/handoff.md" && -f "$DOC/knowledge-base/decisions.md" ]] && command -v git >/dev/null 2>&1; then
  H_TS="$(git -C "$ROOT" log -1 --format=%ct -- documentation/handoff.md 2>/dev/null || true)"
  D_TS="$(git -C "$ROOT" log -1 --format=%ct -- documentation/knowledge-base/decisions.md 2>/dev/null || true)"
  if [[ -n "$H_TS" && -n "$D_TS" && "$D_TS" -gt "$H_TS" ]]; then
    echo "knowledge-base/decisions.md was committed after handoff.md: read its newest entries before treating the handoff's open questions as still open."
  fi
fi

# Stamp lag → suggest shipjaw-upgrade (informational only).
PLUGIN_VER=""
[[ -n "${CLAUDE_PLUGIN_ROOT:-}" && -f "$CLAUDE_PLUGIN_ROOT/.claude/skills/shipjaw-build/VERSION" ]] &&
  PLUGIN_VER="$(tr -d '[:space:]' < "$CLAUDE_PLUGIN_ROOT/.claude/skills/shipjaw-build/VERSION")"
ARCH="$DOC/knowledge-base/architecture.md"
if [[ -n "$PLUGIN_VER" && -f "$ARCH" ]]; then
  STAMP="$(grep -oE '(scaffolded|adopted)-with: shipjaw-(build|adopt)@[0-9.]+[a-z]?' "$ARCH" 2>/dev/null | head -1 | sed 's/.*@//')"
  if [[ -n "$STAMP" && "$STAMP" != "$PLUGIN_VER" ]]; then
    # Dates sort lexically (YYYY.MM.DD); only nudge when the project is older.
    if [[ "$(printf '%s\n%s\n' "$STAMP" "$PLUGIN_VER" | sort | head -1)" == "$STAMP" ]]; then
      echo "Its Shipjaw stamp ($STAMP) is older than the installed Shipjaw ($PLUGIN_VER): mention /shipjaw:shipjaw-upgrade to the user once; do not run it unasked."
    fi
  fi
fi
exit 0
