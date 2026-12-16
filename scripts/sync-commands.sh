#!/usr/bin/env bash
# Sync repo commands/ into local OpenCode + Cursor global command dirs.
# Canonical source: this repo. Does not wipe local-only command files.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
REPO="${REPO:-$ROOT}"
OPENCODE_TARGET="${OPENCODE_TARGET:-$HOME/.config/opencode/commands}"
CURSOR_TARGET="${CURSOR_TARGET:-$HOME/.cursor/commands}"

if [[ ! -d "$REPO/commands" ]]; then
  echo "ERR missing $REPO/commands" >&2
  exit 1
fi

mkdir -p "$OPENCODE_TARGET" "$CURSOR_TARGET"

count=0
while IFS= read -r -d '' f; do
  rel="${f#"$REPO"/commands/}"
  # OpenCode: keep nested path → /c/code-review
  mkdir -p "$OPENCODE_TARGET/$(dirname "$rel")"
  ln -sfn "$f" "$OPENCODE_TARGET/$rel"

  # Cursor: flat kebab name (no documented nested namespaces) → /c-code-review
  cursor_name="${rel%.md}"
  cursor_name="${cursor_name//\//-}"
  ln -sfn "$f" "$CURSOR_TARGET/${cursor_name}.md"

  printf 'OK  %s → OpenCode %s | Cursor /%s\n' "$rel" "/${rel%.md}" "$cursor_name"
  count=$((count + 1))
done < <(find "$REPO/commands" -type f -name '*.md' -print0)

echo "synced $count command(s)"
echo "tip: remove stale local links under $OPENCODE_TARGET and $CURSOR_TARGET if you renamed/moved commands"
