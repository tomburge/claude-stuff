# CLAUDE.md — <repo>

Repo-wide context. Loaded every session and preserved across compaction, so keep
it to what must always hold. Personal working style lives in `~/.claude/CLAUDE.md`;
per-package conventions live in each package's CLAUDE.md and are **imported below**
with `@path`, so they load eagerly at launch (relative to this file).

## Stack & layout

- AWS infrastructure in Python (boto3, CDK). Per-package conventions:
  - `packages/api/` — Python service: @../packages/api/CLAUDE.md
  - `packages/worker/` — Node service: @../packages/worker/CLAUDE.md
  - `packages/web/` — TypeScript app: @../packages/web/CLAUDE.md
- <fill in: where shared types/contracts live, account/environment names, etc.>

## Safety

Command-level rules are enforced in `.claude/settings.json` (read-only allowed,
mutating `aws`/`cdk` prompt, destructive denied). This section covers the gaps
config can't see:

- A `boto3` mutation inside a script runs as plain Python, not an `aws`/`cdk`
  call, so the permission rules don't catch it. Never let a script
  create/update/delete AWS resources without surfacing the intent and getting my
  go-ahead first. Default to dry-run / `describe` / `cdk diff`.
- Never emit secrets, credentials, PHI, or account-identifying data into code,
  logs, output, or commit messages. (Reading secret files is already blocked by
  config; this governs what you generate.)
