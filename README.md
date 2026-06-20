# Claude Code configuration — reference layout

An example of how to configure Claude Code **correctly across every scope
and inheritance level**, on **Linux/Mac** and **Windows**.

The repo is laid out to **mirror exactly where the files live on disk**, so
setup is mostly "copy this folder there." There are two scopes:

| Folder in this repo | Mirrors        | Applies to                          |
| ------------------- | -------------- | ----------------------------------- |
| `user/.claude/`     | `~/.claude/`   | **you**, in every project you open  |
| `project/`          | `<repo>/`      | **this repo**, shared with the team |

```text
user/
  .claude/
    settings.json            → ~/.claude/settings.json   (permissions, env, hooks — Linux/Mac)
    settings-windows.json    → ~/.claude/settings.json   (the Windows variant; see note)
    CLAUDE.md                → ~/.claude/CLAUDE.md        (your personal memory)
    agents/
      scout.md  test-runner.md                    → ~/.claude/agents/   (subagents, every project)
    skills/
      pr-description/SKILL.md (+ template.md)      → ~/.claude/skills/   (skills, every project)
    rules/
      shell-scripts.md                            → ~/.claude/rules/    (modular memory, every project)
    output-styles/
      concise-engineer.md                         → ~/.claude/output-styles/   (system-prompt styles)

project/
  .mcp.json                  → <repo>/.mcp.json          (MCP servers — repo ROOT, not .claude/)
  .claude/
    settings.json            → <repo>/.claude/settings.json   (team permissions + hooks — Linux/Mac)
    settings-windows.json    → <repo>/.claude/settings.json   (the Windows variant; see note)
    CLAUDE.md                → <repo>/.claude/CLAUDE.md        (repo-wide memory)
    agents/
      commit-reviewer.md  pr-reviewer.md  test-author.md  → <repo>/.claude/agents/
    hooks/
      guard-commands.{sh,ps1}  secret-scan.{sh,ps1}        → <repo>/.claude/hooks/   (hook scripts)
    skills/
      safe-aws-change/SKILL.md (+ checklist.md)            → <repo>/.claude/skills/
    rules/
      commit-and-pr.md  infra-security.md                  → <repo>/.claude/rules/   (modular memory)
    output-styles/
      regulated-delivery.md                                → <repo>/.claude/output-styles/
  packages/
    api/CLAUDE.md            → <repo>/packages/api/CLAUDE.md     ┐ per-package memory, imported by
    worker/CLAUDE.md         → <repo>/packages/worker/CLAUDE.md  │ .claude/CLAUDE.md via @path
    web/CLAUDE.md            → <repo>/packages/web/CLAUDE.md     ┘ (eager, loaded at launch)
```

> **The `-windows` filename is a convention of this repo, not Claude Code.**
> Claude Code only ever reads `settings.json`. The two files exist side by side
> here so you can see both variants; when you install, copy the one for your OS
> **to the name `settings.json`**. They differ only because permission rules name
> a shell — Linux/macOS run commands through `Bash(...)`, Windows through
> `PowerShell(...)`. `CLAUDE.md` files and agents are OS-agnostic (the agents
> declare *both* `Bash` and `PowerShell` as tools), so they are not duplicated.
>
> **`.mcp.json` lives at the repo root, not in `.claude/`** — that's where Claude
> Code looks for project MCP servers. Project memory `CLAUDE.md` may sit either at
> the repo root or in `.claude/`; this repo keeps it in `.claude/` to keep the
> root clean. Both are valid.

---

## Scope & inheritance, in order of precedence

When two scopes set the same thing, the **more specific** scope wins. Highest
precedence first:

### Settings (`settings.json`)

1. **Enterprise managed** — `managed-settings.json`, set by IT, cannot be overridden.
2. **Command-line flags** — e.g. `--permission-mode`.
3. **Project local** — `.claude/settings.local.json` (personal, **git-ignored**).
4. **Project shared** — `project/.claude/settings.json` here.
5. **User** — `user/.claude/settings.json` here.

`allow` / `ask` / `deny` lists from each layer are **merged**, with `deny`
always winning over `allow`. So a user-level `deny` on `Read(.env)` can't be
re-allowed by a project; a project-level `ask` on `cdk deploy` adds a prompt on
top of your user defaults.

### Memory (`CLAUDE.md`)

1. **Project, per-package** — `project/packages/api/CLAUDE.md` (and `worker`,
   `web`). By default a nested `CLAUDE.md` loads **only when Claude works in that
   subtree**; here the root imports them with `@path` (see below) so they load
   eagerly. Most specific.
2. **Project, root** — `project/.claude/CLAUDE.md`, loaded every session in this repo.
3. **User** — `user/.claude/CLAUDE.md`, loaded in every project you open.

All layers are **additive** (more specific text takes priority on conflict). Keep
each layer to what only it can know: personal working style in `user/.claude/`,
repo-wide invariants in `project/.claude/CLAUDE.md`, per-package conventions in
the package files.

**Importing with `@path`.** `project/.claude/CLAUDE.md` pulls in the package files
with `@../packages/api/CLAUDE.md` (and `worker`, `web`). Relative imports resolve
against the importing file's directory — `.claude/` — so `../packages/api/CLAUDE.md`
reaches `<repo>/packages/api/CLAUDE.md`. Importing trades the on-demand context
savings for always-on availability; use it when the conventions should apply even
before Claude opens a file in that package. Imported files can themselves import,
up to 4 levels deep.

### Rules (`.claude/rules/`)

Rules are **modular memory** — markdown files in `user/.claude/rules/` and
`project/.claude/rules/`, discovered recursively. They split into two behaviours:

- **No `paths` frontmatter → loaded unconditionally** at launch, same priority as
  `CLAUDE.md`. Use for short, always-true policy.
- **With a `paths:` glob list → loaded on demand** when Claude reads a file
  matching the glob, *anywhere in the tree*.

That glob trigger is the key difference from nested `CLAUDE.md`: a nested
`CLAUDE.md` is tied to its **directory**, while a path-scoped rule travels with the
**files** and can span packages. So this repo uses nested `CLAUDE.md` for
per-package *language* conventions and rules for *cross-cutting* policy.

User rules load **before** project rules, so project rules take priority. The
examples here:

- **User** — `shell-scripts.md` (`paths: **/*.sh`): personal shell conventions
  that apply in every repo, only when a shell script is in play.
- **Project** — `commit-and-pr.md` (no `paths`, always on): team commit/PR
  hygiene. `infra-security.md` (`paths` = CDK/IAM/infra files): least-privilege
  IAM and encryption rules, auto-injected whenever infra code is read — the
  standing counterpart to the on-demand `safe-aws-change` skill.

### Agents

User agents (`user/.claude/agents/` → `~/.claude/agents/`) are available in
**every** project. Project agents (`project/.claude/agents/`) are available **only
in that repo** and, on a name clash, override a user agent. Project agents may
delegate to user agents — here `pr-reviewer` (project) calls `scout` and
`test-runner` (user).

### Hooks

Hooks are declared in `settings.json` under the `hooks` key, so they ride the
same user→project merge as the rest of settings — **both scopes' hooks fire**
(they're additive, not override). They run a shell command on a lifecycle event;
scripts live in `.claude/hooks/`.

- **User** (`user/.claude/settings.json`) — a `Stop` hook that rings the terminal
  bell when Claude finishes. It's an *inline* command, showing a hook needs no
  script file.
- **Project** (`project/.claude/settings.json`) — a `PreToolUse` guard that
  blocks destructive shell commands (`exit 2`), and a `PostToolUse` scan that
  flags secrets written into a file. Both read the tool call as JSON on stdin and
  are referenced via `$CLAUDE_PROJECT_DIR/.claude/hooks/…`.

Hook commands are literal shell, so — like `settings.json` — they are
**OS-specific**: the `-windows` settings variant matches the `PowerShell` tool and
calls the `.ps1` scripts; the Linux/Mac variant matches `Bash` and calls the
`.sh` scripts. Treat them as defense in depth *behind* the permission rules, not a
replacement.

### Skills

Skills are model-invokable (and `/`-invokable) capabilities at
`.claude/skills/<name>/SKILL.md`. They follow the **same inheritance as agents**:
user skills are available in every project; project skills are scoped to the repo
and override a user skill on a name clash.

- **User** (`user/.claude/skills/pr-description/`) — drafts a PR from the branch
  diff. Shows inline `` !`git …` `` context-gathering (gated by `allowed-tools`)
  and *progressive disclosure*: it reads its bundled `template.md` on demand via
  `${CLAUDE_SKILL_DIR}`.
- **Project** (`project/.claude/skills/safe-aws-change/`) — encodes this repo's
  regulated change procedure, restricts itself to read-only `cdk`/test tools with
  `allowed-tools`, and pulls in a bundled `checklist.md`.

### Output styles (`.claude/output-styles/`)

An output style **modifies Claude Code's system prompt** for the whole session —
its role, tone, and format — not just one task. Markdown files with frontmatter in
`user/.claude/output-styles/` and `project/.claude/output-styles/`.

- `keep-coding-instructions: true` **appends** your text to the default
  software-engineering prompt. **The default is `false`, which *removes* the
  built-in coding instructions** and runs only your text — powerful, and a footgun
  in a coding repo, so both examples here set it to `true`.
- **Select** one with `/config` → *Output style* (the old `/output-style` command
  was removed). The choice is saved to **`.claude/settings.local.json`** as
  `"outputStyle": "<name>"` and is read **once at session start** — `/clear` or a
  new session to apply a change.
- Same inheritance as agents/skills: a project style overrides a user style of the
  same name. Built-ins (Default, Proactive, Explanatory, Learning) always exist.

Examples: **user** `concise-engineer` (code-first, cite-the-docs voice for every
project) and **project** `regulated-delivery` (flags PHI/IAM/security impact and
demands sign-off before any AWS mutation).

> How this differs from the others: `CLAUDE.md`/rules add *context* after the
> system prompt; an output style *is* (part of) the system prompt. Reach for it
> only when you want to change Claude's role or voice globally — otherwise prefer
> memory or a skill.

---

## Set up your system (user scope — do once)

Applies to **every** project you open.

### Linux / macOS

```bash
mkdir -p ~/.claude
cp -r user/.claude/. ~/.claude/
rm -f ~/.claude/settings-windows.json   # keep only the OS-correct settings.json
```

### Windows (PowerShell)

```powershell
New-Item -ItemType Directory -Force "$env:USERPROFILE\.claude" | Out-Null
Copy-Item -Recurse -Force user\.claude\* "$env:USERPROFILE\.claude\"
# make settings.json the Windows variant, then drop the example file
Copy-Item -Force "$env:USERPROFILE\.claude\settings-windows.json" "$env:USERPROFILE\.claude\settings.json"
Remove-Item "$env:USERPROFILE\.claude\settings-windows.json"
```

Then review:

- **`settings.json`** — `CLAUDE_AUTOCOMPACT_PCT_OVERRIDE` (context budget), a
  read-only AWS allowlist, denies on secret files, and a `Stop` hook that beeps
  when Claude finishes. Adjust to your tools.
- **`CLAUDE.md`** — your personal working style. Make it yours.
- **agents** — `scout` (read-only researcher) and `test-runner` (runs checks);
  both reusable in any repo.
- **skills** — `pr-description` drafts a PR from the current branch's diff.
- **rules** — `shell-scripts.md` applies your shell conventions whenever you edit
  a `.sh` file, in any project.
- **output styles** — select `concise-engineer` via `/config` → *Output style* if
  you want that voice; it's installed but not active until you pick it.

---

## Set up a project (project scope — once per repo)

Run from your repo root. These files are **checked in** so the whole team shares
them. Below, `<thisrepo>` is wherever you cloned this reference repo.

### Linux / macOS (project)

```bash
mkdir -p .claude
cp -r <thisrepo>/project/.claude/. .claude/
cp    <thisrepo>/project/.mcp.json .mcp.json
rm -f .claude/settings-windows.json            # keep only the OS-correct settings.json
chmod +x .claude/hooks/*.sh                     # hooks must be executable
# per-package memory — copy into each package that exists in your repo
mkdir -p packages/api packages/worker packages/web
cp <thisrepo>/project/packages/api/CLAUDE.md    packages/api/CLAUDE.md
cp <thisrepo>/project/packages/worker/CLAUDE.md packages/worker/CLAUDE.md
cp <thisrepo>/project/packages/web/CLAUDE.md    packages/web/CLAUDE.md
```

### Windows (PowerShell, project)

```powershell
New-Item -ItemType Directory -Force .claude | Out-Null
Copy-Item -Recurse -Force <thisrepo>\project\.claude\* .claude\
Copy-Item -Force .claude\settings-windows.json .claude\settings.json   # use the Windows variant
Remove-Item .claude\settings-windows.json
Copy-Item <thisrepo>\project\.mcp.json .mcp.json
# per-package memory — copy into each package that exists in your repo
New-Item -ItemType Directory -Force packages\api, packages\worker, packages\web | Out-Null
Copy-Item <thisrepo>\project\packages\api\CLAUDE.md    packages\api\CLAUDE.md
Copy-Item <thisrepo>\project\packages\worker\CLAUDE.md packages\worker\CLAUDE.md
Copy-Item <thisrepo>\project\packages\web\CLAUDE.md    packages\web\CLAUDE.md
```

Then:

1. **Edit `.claude/CLAUDE.md`** — replace the `<repo>` / `<fill in…>` placeholders
   with your real stack, account names, and invariants.
2. **Match the package `CLAUDE.md` files to your layout, and keep the `@path`
   imports in sync.** This repo ships examples for a Python `api`, a Node
   `worker`, and a TypeScript `web` package under `packages/`, each imported from
   `.claude/CLAUDE.md` via `@../packages/<pkg>/CLAUDE.md`. If you rename or drop a
   package, update or remove its import line — a dangling import resolves to
   nothing.
3. **Wire `.mcp.json`** to your actual MCP servers; the listed servers must also
   appear in `enabledMcpjsonServers` in `.claude/settings.json` to load.
4. **Read the hook scripts before trusting them.** Hooks run automatically with
   your privileges on every matching tool call — `guard-commands` and
   `secret-scan` here are examples; tune the patterns to your repo and confirm
   they do what you expect.
5. **Adjust the `safe-aws-change` skill** (and add your own) to match your real
   workflow and stack.
6. **Tune the rules' `paths` globs** in `.claude/rules/` to your repo's layout so
   `infra-security.md` triggers on your actual CDK/IAM files.
7. **Optionally activate the `regulated-delivery` output style** via `/config` →
   *Output style*. It changes the system prompt for the whole session, so it's
   opt-in — the file ships, but no style is forced on the team.
8. **git-ignore your local layer:** add `.claude/settings.local.json` to
   `.gitignore` and put personal, machine-specific overrides there — never in the
   shared `settings.json` (this is also where the selected `outputStyle` is saved).

> **Enterprise managed settings** (optional, set by IT) live outside the repo:
> macOS `/Library/Application Support/ClaudeCode/managed-settings.json`,
> Linux/WSL `/etc/claude-code/managed-settings.json`,
> Windows `C:\ProgramData\ClaudeCode\managed-settings.json`.

---

## Verify

```bash
claude config list      # effective settings after all scopes merge
claude doctor           # checks config + MCP server health
```

Inside a session, `/agents` lists resolved subagents, `/memory` shows the loaded
`CLAUDE.md` layers, and `/permissions` shows the active allow/ask/deny rules —
use them to confirm each scope landed where you expect.

## Configuration File Schemas

- [Claude Code Keybindings](https://www.schemastore.org/claude-code-keybindings.json)
- [Claude Code Marketplace](https://www.schemastore.org/claude-code-marketplace.json)
- [Claude Code Plugin](https://www.schemastore.org/claude-code-plugin-manifest.json)
- [Claude Code Settings](https://www.schemastore.org/claude-code-settings.json)
