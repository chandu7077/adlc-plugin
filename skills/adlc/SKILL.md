---
name: adlc
description: Spec-driven Agentic Development Lifecycle (ADLC) orchestrator. Use this skill whenever the user wants to start a new feature or project with spec-driven development, asks "what phase am I in", asks how the ADLC workflow works, mentions spec-driven development, SDD, spec-first, API-first development, or wants to resume an in-progress ADLC workflow. Also use when the user invokes any lifecycle activity without naming a specific phase (e.g. "let's build feature X properly", "kick off the lifecycle for this").
---

# ADLC — Spec-Driven Agentic Development Lifecycle

The spec is the source of truth. Code is the build output. Every phase produces a file on disk that the next phase reads — nothing important lives only in conversation context.

## The pipeline

```
[/adlc:baseline]* → /adlc:constitution → /adlc:specify → /adlc:design-api
      → /adlc:plan → /adlc:tasks → /adlc:implement → /adlc:verify → /adlc:ship

* baseline only for brownfield (existing code)
```

**Gating model (hybrid autonomy):**
- Phases `constitution` through `tasks` are HUMAN-GATED. Each phase ends by presenting its artifact and STOPPING for explicit approval. Never proceed to the next phase without recorded approval.
- `implement` is AUTONOMOUS (Ralph loop): one task per iteration, tests must pass, commit, repeat. The Stop hook keeps the loop running until all tasks are done or max iterations hit.
- Tasks marked `"gate": true` in tasks.json pause the loop for human sign-off even mid-run.

## Workflow state

All state lives in the target repo:

```
.adlc/
├── state.json          # current phase, approvals, active feature
├── ralph.json          # Ralph loop state (created by /adlc:implement)
specs/
├── decisions.md        # append-only architecture decision log
└── NNN-feature-name/
    ├── spec.md         # WHAT + WHY (EARS acceptance criteria)
    ├── api/openapi.yaml# the contract (API-spec-first)
    ├── plan.md         # HOW (architecture, stack, data model)
    ├── tasks.json      # small, ordered, verifiable work units
    └── progress.md     # Ralph loop journal
constitution.md          # immutable project principles (12-factor etc.)
```

## How to route

1. Read `.adlc/state.json` if it exists. If it does, report the current phase and pending approvals, then continue from there.
2. If no state exists:
   - Repo has meaningful existing code → start with `/adlc:graph` (build the knowledge graph), then `/adlc:baseline`.
   - Empty/new repo → start with `/adlc:constitution`; run `/adlc:graph` once enough code exists to be worth mapping.
3. To begin a phase, invoke the matching skill (e.g. `/adlc:specify`). Each phase skill knows its own entry checks and exit criteria.

## Graph-First Protocol (token discipline — applies to every phase)

When `.adlc/state.json` has `graph.enabled: true`, 60–70% of CODE context must come from Graphify knowledge-graph queries (graphify MCP tools), not file reads:
- Canon (constitution/spec/plan/contract/tasks/progress) is always read directly — it's small and it's the source of truth.
- For code: query the graph first (components, neighbors, communities), put the files it points at into `.adlc/read-targets.json`, and read only those. Any file you will EDIT must still be read directly.
- EXTRACTED edges are facts for navigation; INFERRED/AMBIGUOUS edges are leads — confirm against files before any verdict depends on them.
- Refresh the graph when HEAD moves (incremental, cheap). If graphify is unavailable, phases degrade to direct reads — never block the lifecycle on it.
Full protocol: the `graph` skill.

## Phase entry rule (enforce strictly)

Before running any phase, verify in `.adlc/state.json` that the previous phase has `"approved": true`. If not, stop and tell the user which approval is missing. The only exception is `baseline` and `constitution`, which have no predecessor.

## state.json shape

```json
{
  "active_feature": "001-user-auth",
  "phases": {
    "baseline":   {"status": "done", "approved": true},
    "constitution": {"status": "done", "approved": true},
    "specify":    {"status": "done", "approved": true},
    "design-api": {"status": "in_progress", "approved": false},
    "plan":       {"status": "pending", "approved": false},
    "tasks":      {"status": "pending", "approved": false},
    "implement":  {"status": "pending", "approved": false},
    "verify":     {"status": "pending", "approved": false},
    "ship":       {"status": "pending", "approved": false}
  }
}
```

Update this file at the start and end of every phase. Record approval ONLY when the human explicitly says so (e.g. "approved", "looks good, proceed").
