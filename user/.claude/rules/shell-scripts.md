---
paths:
  - "**/*.sh"
  - "**/*.bash"
---

# Shell script conventions

`paths`-scoped and at **user** scope, so it rides along in every project whenever
I touch a shell script — without bloating any single repo's CLAUDE.md.

- Start with `#!/usr/bin/env bash` and `set -euo pipefail`.
- Quote every expansion: `"$var"`, `"${arr[@]}"`. Prefer `[[ … ]]` over `[ … ]`.
- Check a command exists before using it (`command -v jq >/dev/null`) and degrade
  gracefully when it doesn't.
- Prefer `printf` over `echo` for anything with escapes or untrusted content.
- Read stdin once into a variable rather than consuming it twice.
- Keep scripts POSIX-friendly only when they must run under `sh`; otherwise target
  bash and say so in the shebang.
