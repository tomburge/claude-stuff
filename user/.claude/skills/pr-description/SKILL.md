---
name: pr-description
description: Draft a pull-request title and body from the current branch's diff, following my template. Use when I ask to "write the PR", "draft a PR description", or "open a PR".
allowed-tools: Bash(git status:*), Bash(git log:*), Bash(git diff:*), Bash(git merge-base:*), Read
---

Write a pull-request description for the current branch.

## Gather context (runs before you read this)

- Branch & status: !`git status -sb`
- Commits vs. upstream: !`git log --oneline @{u}..HEAD 2>/dev/null || git log --oneline -10`
- Diff stat vs. main: !`git diff --stat "$(git merge-base HEAD origin/main 2>/dev/null || echo HEAD~1)"..HEAD`

## Write it

Read `${CLAUDE_SKILL_DIR}/template.md` and follow its structure exactly. Fill each
section only from the diff above — do not invent changes that aren't there. Keep
the summary to 1–3 sentences; under "What changed" list only user-visible or
behavioural changes, not every touched line.

Output the finished title and body as one markdown block I can paste into the PR.
