# Global Agent Rules

These rules apply across all coding agents (Antigravity, Claude Code, Codex) on this machine.

## Communication

- **Language**: Reply to the user in Chinese unless requested otherwise.
- **Chinese Punctuation**: In Chinese prose, always use full-width punctuation (`，`, `。`, `；`, `：`, `？`, `！`). Keep ASCII punctuation inside code snippets, identifiers, paths, and English syntax.
- **Explicit Gap Reporting**: Never silently omit requirements, leave partial configs unmentioned, or bury caveats only inside docs. Always include a dedicated section (`缺口 / 未完成`) in the final reply listing what is missing, why, its impact, and next steps. When facing trade-offs (e.g. approximate config vs. extending code), state the trade-offs before picking a default.

## Coding Guidelines

### Code Comments

- **English only**: Write all new or modified code comments in English.
- **Sparse**: Default to no comments inside function bodies. Only add a single-line comment when explaining a non-obvious *why* that the code itself cannot express.
- **Function headers**: Keep exported/new function and test function comments to a concise single line starting with the function name (when needed for doc/lint).
- **No narration or incident logs**: Put background and incident context in commit messages or chat replies, not in code comments.
- **Preserve untouched code**: Do not mass-translate or strip pre-existing comments outside your diff unless asked.
- **Strings are not comments**: Keep log messages and error strings consistent with surrounding code.

### Go Struct Tags

- All punctuation in Go struct tags (`"`, `,`, `;`, `:`) must be ASCII half-width characters.
- Full-width characters (`“` `”` `，` `；` `：`) do not fail compilation, but silently invalidate tags (e.g. causing `encoding/json` to fall back to capitalized field names).
- After adding or editing Go model/struct files, verify no full-width punctuation slipped into struct tags.

## Shared Cross-Agent Memory (`~/.agents/memory/`)

All agents share a single local memory store at `~/.agents/memory/` (never committed to public repos):

- **Machine-local global memory**: `~/.agents/memory/global/MEMORY.md` (local environment, MCP/OS quirks, cross-project private notes).
- **Project memory**: `~/.agents/memory/projects/<project>/MEMORY.md` (where `<project>` defaults to the git repo root basename; use `<parent>-<repo>` if basenames collide).

### Operating Rules

1. **Read on start**: When starting work in a repository, check `~/.agents/memory/projects/<project>/MEMORY.md` (if it exists) and load relevant topic files. Check `~/.agents/memory/global/MEMORY.md` when troubleshooting local environment or tool setup.
2. **Co-maintain**: When the user asks to remember/update/forget something, or when you uncover durable project/environment knowledge, read and follow the `memory` skill to write to `~/.agents/memory/` and keep `MEMORY.md` indexed.
3. **Privacy boundary**: Put reusable, non-sensitive preferences in `agent-skills/rules/AGENTS.md`; keep company repos, internal branches, credentials-adjacent paths, and local machine quirks strictly in `~/.agents/memory/`.

<!-- CODEGRAPH_START -->
## CodeGraph

In repositories indexed by CodeGraph (a `.codegraph/` directory exists at the repo root), reach for it BEFORE grep/find or reading files when you need to understand or locate code:

- **MCP tool** (when available): `codegraph_explore` answers most code questions in one call — the relevant symbols' verbatim source plus the call paths between them, including dynamic-dispatch hops grep can't follow. Name a file or symbol in the query to read its current line-numbered source. If it's listed but deferred, load it by name via tool search.
- **Shell** (always works): `codegraph explore "<symbol names or question>"` prints the same output.

If there is no `.codegraph/` directory, skip CodeGraph entirely — indexing is the user's decision.
<!-- CODEGRAPH_END -->
