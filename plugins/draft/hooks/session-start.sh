#!/bin/bash
# At the start of a session, after /clear and after a compaction: print the note beside this script. Codex's hooks
# pass "codex" and get its own note (hooks/codex-hooks.json); anything else gets Claude Code's.
cat > /dev/null
HERE="$(dirname "$0")"
if [ "${1:-}" = "codex" ]; then cat "$HERE/session-start.codex.md"; else cat "$HERE/session-start.md"; fi
exit 0
