---
name: safe-aws-change
description: The required procedure for making an AWS/CDK change in this repo — diff first, check IAM blast radius, never deploy without sign-off. Use before modifying CDK stacks, IAM policies, or anything under api/ infrastructure.
disable-model-invocation: false
allowed-tools: Bash(cdk synth:*), Bash(cdk diff:*), Bash(cdk ls:*), Bash(uv run pytest:*), Read, Grep
---

Make the change safely. This repo runs in regulated multi-account AWS. Read
`${CLAUDE_SKILL_DIR}/checklist.md` now and work through it top to bottom — stop at
the first item you can't satisfy and report it.

## Hard rules (do not violate)

- **Never deploy.** `cdk deploy` / `cdk destroy` and any `aws` mutation require my
  explicit go-ahead. Stop and ask; show me `cdk diff` output first.
- A `boto3` mutation inside a Python script is not an `aws`/`cdk` call, so neither
  the permission rules nor the `guard-commands` hook will catch it. Surface any
  such mutation before running it.
- Never put secrets, credentials, PHI, or account identifiers into code, logs,
  diffs, or commit messages.

## Procedure

1. `cdk ls` to find the affected stack(s); `cdk synth` then `cdk diff <stack>`.
2. Walk the checklist, paying special attention to IAM scope and data handling.
3. Add or update tests and run them read-only (`uv run pytest`).
4. Summarize the diff, the blast radius, and exactly what needs my approval —
   then stop. Do not deploy.
