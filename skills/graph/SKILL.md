---
name: graph
description: Build, refresh, and query the Graphify knowledge graph that powers token-efficient ADLC phases. Use whenever the user mentions graphify, knowledge graph, graph-first, wants to reduce token usage on a large repo, before /adlc:baseline on any brownfield repo, or whenever another ADLC phase reports a missing or stale graph.
---

# /adlc:graph — The knowledge graph layer

Goal: 60–70% of CODE context comes from graph queries instead of file reads. The graph is for **navigation and scoping**; files remain ground truth for **verification and editing**.

## Setup / build

1. Check availability: is the `graphify` MCP server connected (tools available) or the CLI installed? If neither, tell the user how to enable it (see plugin README) and record `"graph": {"enabled": false}` in `.adlc/state.json` — all phases then fall back to direct file reads. Never hard-fail the lifecycle over a missing optimization.
2. Build/refresh the graph over the repo (respect `.graphifyignore`; exclude `specs/`, `.adlc/`, lockfiles). Graphify's per-file SHA256 cache makes incremental refreshes cheap — refresh liberally, rebuild rarely.
3. Read `GRAPH_REPORT.md` once after a build — god nodes, communities, and surprising connections are the cheapest possible architecture overview.
4. Record in `.adlc/state.json`:

```json
"graph": {"enabled": true, "built_at": "<ISO>", "head_sha": "<git rev-parse HEAD>"}
```

## Freshness rule

Before any graph-dependent phase: if `git rev-parse HEAD` ≠ `graph.head_sha`, run an incremental refresh and update the record. The Ralph loop refreshes after every task commit.

## The Graph-First Protocol (all phases follow this)

1. **Canon is always read directly** — constitution.md, spec.md, plan.md, api/openapi.yaml, tasks.json, progress.md, decisions.md. They are small and they are the source of truth.
2. **Code context starts at the graph**: query for the relevant nodes/communities/neighbors FIRST; then read only the files the graph points at. Maintain the current allowed set in `.adlc/read-targets.json`:

```json
{"targets": ["src/auth/middleware.py", "src/auth/jwt.py"]}
```

3. **Trust tiers**: EXTRACTED edges may be used as facts for navigation. INFERRED/AMBIGUOUS edges are leads, not facts — never base a verification verdict, a breaking-change call, or a task's "done" on them; confirm against the file.
4. **Edit rule**: any file you are about to modify must be read directly first (and added to read-targets). The graph never substitutes for reading code you change.
5. **Escape hatch**: when you genuinely need an off-target file, append it to read-targets with a one-line reason in progress.md. The advisory hook allows a few exploratory reads per iteration, then asks you to route through the graph or the escape hatch — that friction is intentional.

## Typical queries by phase

- baseline: communities + god nodes (architecture), nodes typed route/endpoint/handler (API extraction), config/env access points (12-factor scoping)
- plan: neighbors and paths from the components a feature touches → blast radius
- tasks: per task, the files its requirement's components live in → `files` hints in tasks.json
- implement: the active task's `files` + 1-hop neighbors → read-targets for the iteration
- verify: changed files (git diff) + 1-hop graph neighbors → review scope
