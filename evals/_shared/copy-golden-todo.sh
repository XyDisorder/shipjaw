#!/usr/bin/env bash
# Shared scaffold: copies fixtures/golden-todo into the empty eval workspace.
# Each case's fixture.sh is a symlink-free one-liner that sources this file.
set -euo pipefail
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
SRC="$REPO/fixtures/golden-todo"
[[ -f "$SRC/documentation/INDEX.md" ]] || { echo "golden-todo fixture not found at $SRC" >&2; exit 1; }
cp -R "$SRC/." .
