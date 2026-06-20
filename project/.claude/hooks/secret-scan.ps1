# PostToolUse hook (matcher: Edit|Write) — flag secrets/PHI that just got written
# into a file. Permissions block *reading* secret files; this governs what gets
# *written*. The edit has already happened, so exit 2 doesn't undo it — it
# surfaces the problem to Claude so it reverts. Receives the tool call as JSON
# on stdin (tool_input.file_path is the file that changed).
$ErrorActionPreference = 'Stop'
$raw = [Console]::In.ReadToEnd()
try { $file = ($raw | ConvertFrom-Json).tool_input.file_path } catch { exit 0 }
if (-not $file -or -not (Test-Path -LiteralPath $file)) { exit 0 }

# Obvious secret shapes: AWS access keys, private keys, inline secret assignments.
$patterns = @(
  'AKIA[0-9A-Z]{16}',
  '-----BEGIN [A-Z ]*PRIVATE KEY-----',
  'aws_secret_access_key\s*='
)
if (Select-String -LiteralPath $file -Pattern $patterns -Quiet) {
  [Console]::Error.WriteLine("Possible secret written to $file — remove it and use a secret store / env var instead.")
  exit 2
}

exit 0
