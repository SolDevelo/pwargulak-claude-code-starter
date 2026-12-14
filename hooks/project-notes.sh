#!/usr/bin/env bash
# SessionStart hook: load the notes for the git repo this session starts in.
# Prints projects/<repo-name>.md and points at runbooks/<repo-name>.md.
# Whatever this prints is added to the session's context. It never fails loudly.
notes="${CLAUDE_NOTES:-$HOME/claude-notes}"
cwd=$(sed -n 's/.*"cwd"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' 2>/dev/null | sed -n 1p)
[ -d "$cwd" ] || cwd=$PWD
top=$(git -C "$cwd" rev-parse --show-toplevel 2>/dev/null) || exit 0
name=$(basename "$top")
project="$notes/projects/$name.md"
runbook="$notes/runbooks/$name.md"
if [ -f "$project" ]; then
  echo "Project notes for $name ($project):"
  echo
  cat "$project"
fi
if [ -f "$runbook" ]; then
  echo
  echo "Runbook for $name: $runbook ($(grep -c '^## ' "$runbook") task sections). Read it before repeating a step it may record."
fi
exit 0
