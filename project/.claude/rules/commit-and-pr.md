# Commit & PR hygiene

No `paths` frontmatter, so this loads unconditionally at launch (same priority as
`.claude/CLAUDE.md`) and applies to every change in the repo.

- **Conventional Commits.** `type(scope): summary` in the imperative mood —
  `feat`, `fix`, `refactor`, `test`, `docs`, `chore`, `ci`. Subject ≤ 72 chars.
- **One logical change per commit.** Don't bundle unrelated edits.
- **Never put secrets, credentials, PHI, or account identifiers** in commit
  messages, PR titles/bodies, or branch names. (Reading secret files is blocked by
  permissions; this governs what you *write*.)
- **Explain the why.** The body says what changed and why, not a restatement of
  the diff.
- Don't reference internal ticket contents that name patients, customers, or
  account numbers — link the ticket ID instead.
