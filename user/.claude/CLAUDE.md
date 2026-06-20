# ~/.claude/CLAUDE.md — personal defaults (all projects)

How I work, regardless of repo. Project and nested CLAUDE.md files layer
repo-specific context on top of this.

## Context budget

The 40% auto-compaction trigger is set in `~/.claude/settings.json`
(`CLAUDE_AUTOCOMPACT_PCT_OVERRIDE`). Stay ahead of it — auto-compaction is lossy:

- **Monitor + reset:** `/context` to watch fill. `/clear` between unrelated
  tasks. One task per session — don't let an old task's hay sit in the window.
- **Compact with intent:** near the ceiling, `/compact <what to preserve>` with
  explicit keep-instructions rather than the generic summary, which discards
  reasoning and keeps only open files + latest diff.

## Context hygiene

- Don't read whole large files. Use targeted reads, line ranges, and grep.
- Use subagents (Task tool) for exploration and search so raw tool output stays
  out of the main window — return only the conclusion.
- Reference docs and files by path; don't paste large blobs into context.
- Plan multi-file changes first, confirm the plan, then execute.
- Prefer an absolute token budget over a % when on extended-context models.

## Working style

- Code-first and concise. No preamble or postamble; show the code/command.
- Ground answers in **official documentation**, not community convention. Cite
  the doc when a claim is load-bearing.
