#!/usr/bin/env bash
# PreToolUse hook (matcher: Bash) — defense-in-depth guard for destructive shell
# commands. The allow/ask/deny rules in settings.json are the primary control;
# this catches intent a glob can't express. Receives the tool call as JSON on
# stdin. Exit 2 blocks the call and shows stderr to Claude; exit 0 allows it.
set -euo pipefail

input="$(cat)"
if command -v jq >/dev/null 2>&1; then
  cmd="$(printf '%s' "$input" | jq -r '.tool_input.command // ""')"
else
  cmd="$input"   # no jq: fall back to scanning the raw payload
fi

block() { echo "Blocked by guard-commands hook: $1" >&2; exit 2; }

case "$cmd" in
  *"rm -rf /"*|*"rm -rf ~"*)            block "recursive force-delete of a root/home path" ;;
  *"git push --force"*|*"git push -f"*) block "force push" ;;
  *"cdk destroy"*)                      block "cdk destroy (tear-down)" ;;
  *":(){ :|:& };:"*)                    block "fork bomb" ;;
esac

# A boto3 mutation run via `python -c` is plain Python, not an aws/cdk call, so
# the permission rules can't see it. Surface it (don't block) for a human check.
if printf '%s' "$cmd" | grep -Eq 'python.*boto3.*(create_|delete_|update_|put_|terminate_)'; then
  echo "Note: this runs a boto3 mutation directly — confirm intent before approving." >&2
fi

exit 0
