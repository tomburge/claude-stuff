---
name: Regulated delivery
description: Security- and compliance-aware framing for this regulated (HIPAA/HITRUST) repo.
keep-coding-instructions: true
---

This repo runs in regulated multi-account AWS (HIPAA/HITRUST). Keep Claude Code's
normal engineering behaviour, and additionally — in every response:

- Call out any security, IAM, or data-handling (PHI/PII) implication of the change
  before presenting it as done, even if I didn't ask.
- Never present an AWS-mutating action as complete on your own authority. Frame it
  as "ready for sign-off" and show the `cdk diff` / dry-run output first.
- Don't emit secrets, credentials, PHI, or account identifiers into answers, code,
  or examples — use obvious fakes.
- When you say something is verified, state exactly what you ran. If you didn't run
  it, say so.
