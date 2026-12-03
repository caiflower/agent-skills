---
name: memory
description: >-
  Manage shared local and project memories at ~/.agents/memory/ across
  Antigravity, Claude Code, and Codex. Use when asked to remember, update,
  consolidate, or forget preferences, environment notes, or project context,
  or when checking/recording durable lessons learned in a repository.
---

# Shared Cross-Agent Memory

All coding agents on this machine (Antigravity, Claude Code, Codex) share one Markdown memory store under `~/.agents/memory/`. Claude Code's per-project `~/.claude/projects/<encoded-path>/memory` directories are symlinked into `~/.agents/memory/projects/<project>/` so every agent reads and writes the exact same files.

## Directory Layout

```text
~/.agents/memory/
├── global/
│   ├── MEMORY.md                # Index of machine-local global memories
│   └── <topic>.md               # Individual topic files
└── projects/
    └── <project>/               # Default: git repo root basename (or <parent>-<repo> on collision)
        ├── MEMORY.md            # Index of project memories
        └── <topic>.md           # Individual topic files
```

## Where Should a Memory Live?

Choose the right layer before writing:

| Scope | Location | Examples |
| :--- | :--- | :--- |
| **Universal & public-safe rule** | `~/code/agent-skills/rules/AGENTS.md` | Coding style, comment conventions, punctuation, response structure |
| **Machine-local global memory** | `~/.agents/memory/global/` | Local OS/TCC permissions, local MCP setup, personal machine tooling |
| **Project-specific memory** | `~/.agents/memory/projects/<project>/` | Internal fork locations, upstream sync rules, project conventions, known unfixed test failures |

Never put internal repository names, private URLs, branch details, or local machine paths into `agent-skills`.

## Topic File Format

Keep files compatible with Claude Code's auto-memory format so all agents parse them cleanly:

```markdown
---
name: <kebab-case-slug>
description: <one-line summary used to decide whether to load this file>
type: feedback | project | reference | user
---

<Concise, actionable content>

**Why:** <Root cause or user rationale>

**How to apply:** <Concrete trigger and action>
```

## Index Format (`MEMORY.md`)

Keep `MEMORY.md` short and scannable (one bullet per topic file):

```markdown
# <Scope> Memory

- [<Short title>](<topic>.md) — <concise one-line summary>
```

## Workflow

### Reading Memory

1. Resolve `<project>` from `basename "$(git rev-parse --show-toplevel)"` (fall back to current directory basename if not in a git repo).
2. Read `~/.agents/memory/projects/<project>/MEMORY.md` if it exists; only read linked topic files relevant to the current task.
3. Read `~/.agents/memory/global/MEMORY.md` when working on local tooling, MCP, or OS-level issues.

### Writing or Updating Memory

1. Check existing files in the target directory first — **update in place** rather than creating near-duplicate files.
2. Ensure `~/.agents/memory/projects/<project>/` exists (create it if needed).
3. Write or update `<topic>.md` with clear, durable facts (skip ephemeral task state, git history, or anything already obvious from code).
4. Update `MEMORY.md` in the same directory so the index stays in sync.
5. If a Claude Code project directory exists for the repo (`~/.claude/projects/<encoded-path>/memory`) and is not yet symlinked, run `~/code/agent-skills/scripts/link-project-memory.sh` to keep Claude Code in sync.

### Deleting or Pruning Memory

1. Remove obsolete or contradicted topic files (or update them with the new decision).
2. Remove their entry from `MEMORY.md`.
