# ADLC — Spec-Driven Agentic Development Lifecycle Plugin for Claude Code

The spec is the source of truth; code is the build output. This plugin packages a full
spec-driven lifecycle as Claude Code skills, subagents, and hooks:

```
[/adlc:baseline]* → /adlc:constitution → /adlc:specify → /adlc:design-api
      → /adlc:plan → /adlc:tasks → /adlc:implement → /adlc:verify → /adlc:ship
                                         ▲ Ralph loop (autonomous)
* brownfield only
```

**Hybrid autonomy**: phases through `tasks` are human-gated (each ends with an approval
stop). `implement` runs a Ralph loop — one task per fresh-context iteration, tests must
pass, commit, repeat — driven by a Stop hook, with `max_iterations` as the safety net and
per-task `"gate": true` flags that pause for human sign-off on risky work (migrations,
auth, payments).

**Built-in enforcement**:
- Graph-first context (token reduction): when a [Graphify](https://graphify.net) knowledge
  graph is available, 60–70% of CODE context comes from graph queries (via the bundled
  `graphify-mcp` MCP server) instead of file reads. The spec canon and any file being
  edited are always read directly; INFERRED graph edges never ground a verdict. An
  advisory PreToolUse hook allows 5 free off-graph exploratory reads per iteration,
  then asks for a graph query or a deliberate `.adlc/read-targets.json` entry (audit
  trail). No graph installed → everything degrades gracefully to direct reads.
- 12-factor app compliance: a constitution template encoding all twelve factors, a
  `twelve-factor-auditor` subagent, and a PostToolUse hook that flags violations
  (hardcoded config/secrets, file logging, local session state) the moment files are written.
- API-spec-first: OpenAPI 3.1 authored and approved before code, Spectral lint,
  oasdiff breaking-change gate, Schemathesis/Dredd contract tests as the loop's oracle.
- Independent verification: `code-reviewer`, `api-contract-guardian`, and
  `spec-reviewer` subagents run in fresh contexts — the implementer never grades itself.

**Graphify setup** (optional but recommended for brownfield/large repos): install Graphify
per its docs, build the graph at the repo root, and ensure the `graphify-mcp` entry point
is on PATH (the plugin's `.mcp.json` launches it; adjust args there to match your Graphify
version). Then run `/adlc:graph` once — it records graph state in `.adlc/state.json` and
keeps it fresh via incremental refreshes after every Ralph-loop commit.

## Install

From a marketplace (push this directory to a git repo first):

```bash
/plugin marketplace add <your-org>/<this-repo>
/plugin install adlc@adlc-marketplace
```

Or for local development:

```bash
claude --plugin-dir /path/to/adlc-plugin
# or add the path via /plugin in an interactive session
```

Optional but recommended tooling in target repos: `jq` (required for the Ralph loop),
`oasdiff`, Node (for `npx spectral`/`prism`), `schemathesis`.

## Quick start

```text
# Brownfield repo
> /adlc:graph             # build the Graphify knowledge graph (token saver)
> /adlc:baseline          # as-built spec + extracted OpenAPI + 12-factor audit
# Greenfield or after baseline
> /adlc:constitution      # tailor & approve principles
> /adlc:specify           # EARS spec — approve
> /adlc:design-api        # OpenAPI 3.1 contract — approve
> /adlc:plan              # architecture/tests — approve
> /adlc:tasks             # task breakdown + gates — approve (last gate!)
> /adlc:implement         # go AFK; Ralph loop runs until done/gated/max-iter
> /adlc:verify            # independent subagent verification
> /adlc:ship              # changelog, docs sync, PR
```

State lives in your repo: `constitution.md`, `specs/NNN-feature/{spec.md, api/openapi.yaml,
plan.md, tasks.json, progress.md}`, `specs/decisions.md`, `.adlc/state.json`.
Memory persists across loop iterations via files and git — never conversation context.

## Layout

| Path | Purpose |
|------|---------|
| `skills/` | The `graph` layer + nine lifecycle phases + `adlc` router (invocable as `/adlc:<phase>`) |
| `agents/` | spec-reviewer, api-contract-guardian, code-reviewer, twelve-factor-auditor |
| `hooks/pretool-graph-first.sh` | PreToolUse advisory: nudges code reads through the knowledge graph |
| `hooks/stop-ralph.sh` | Stop hook: drives the Ralph loop deterministically off `tasks.json` |
| `hooks/posttool-12factor.sh` | PostToolUse: scans written files for 12-factor violations |
| `hooks/precommit-contract.sh` | Contract lint + breaking-change gate (also installable as a git pre-commit hook: `precommit-contract.sh install-git-hook`) |
| `templates/` | constitution, EARS spec, plan, tasks schema, OpenAPI skeleton, progress journal |

## Safety notes

- The Ralph loop only starts on a human-approved `tasks.json` and always respects
  `max_iterations`. Gated tasks deactivate the loop and wait for explicit approval.
- Tests and the API contract are never weakened to get green — that's a constitution
  violation (Article C3/B1) and a blocker finding in verify.
