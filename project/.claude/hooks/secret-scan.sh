#!/usr/bin/env bash
# PostToolUse hook (matcher: Edit|Write) — flag secrets/PHI that just got written
# into a file. Permissions block *reading* secret files; this governs what gets
# *written*. The edit has already happened, so exit 2 doesn't undo it — it
# surfaces the problem to Claude so it reverts. Receives the tool call as JSON
# on stdin (tool_input.file_path is the file that changed).
set -euo pipefail

input="$(cat)"
command -v jq >/dev/null 2>&1 || exit 0
file="$(printf '%s' "$input" | jq -r '.tool_input.file_path // ""')"
[ -n "$file" ] && [ -f "$file" ] || exit 0

# Obvious secret shapes: AWS access keys, private keys, inline secret assignments.
if grep -Eniq 'AKIA[0-9A-Z]{16}|-----BEGIN [A-Z ]*PRIVATE KEY-----|aws_secret_access_key[[:space:]]*=' "$file"; then
  echo "Possible secret written to $file — remove it and use a secret store / env var instead." >&2
  exit 2
fi

exit 0
