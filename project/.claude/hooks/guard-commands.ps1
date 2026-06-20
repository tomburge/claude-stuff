# PreToolUse hook (matcher: PowerShell) — defense-in-depth guard for destructive
# commands. The allow/ask/deny rules in settings.json are the primary control;
# this catches intent a glob can't express. Receives the tool call as JSON on
# stdin. Exit 2 blocks the call and shows stderr to Claude; exit 0 allows it.
$ErrorActionPreference = 'Stop'
$raw = [Console]::In.ReadToEnd()
try { $cmd = ($raw | ConvertFrom-Json).tool_input.command } catch { $cmd = $raw }
if (-not $cmd) { exit 0 }

function Block($why) {
  [Console]::Error.WriteLine("Blocked by guard-commands hook: $why")
  exit 2
}

switch -Regex ($cmd) {
  'Remove-Item\s+.*-Recurse.*-Force.*[\\/~]' { Block 'recursive force-delete' }
  'rm\s+-rf\s+[/~]'                          { Block 'recursive force-delete' }
  'git push\s+(--force|-f)\b'                { Block 'force push' }
  'cdk destroy'                              { Block 'cdk destroy (tear-down)' }
}

# A boto3 mutation run via `python -c` is plain Python, not an aws/cdk call, so
# the permission rules can't see it. Surface it (don't block) for a human check.
if ($cmd -match 'python.*boto3.*(create_|delete_|update_|put_|terminate_)') {
  [Console]::Error.WriteLine('Note: this runs a boto3 mutation directly — confirm intent before approving.')
}

exit 0
