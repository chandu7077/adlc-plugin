---
name: baseline
description: Reverse-engineer specs from an existing (brownfield) codebase before making changes. Use whenever the user wants to apply spec-driven development to existing code, asks to "baseline" a repo, wants an as-built spec, wants an OpenAPI spec extracted from current endpoints, or wants a 12-factor audit of an existing app. Always run this before /adlc:specify on any repo that already contains application code.
---

# /adlc:baseline — Reverse-engineer the as-built spec (brownfield entry point)

Goal: produce a truthful "as-built" picture of the system so new work can be specified as a DELTA against reality, not against guesses.

## Steps

1. **Build the graph first.** Run `/adlc:graph` if not already built. Then survey via the graph, not a crawl: read `GRAPH_REPORT.md` (god nodes = architectural hubs, communities = module map, surprising connections = hidden coupling), and query the graphify MCP tools for languages, entry points, services, data stores, and external dependencies. Read actual files only where the graph is ambiguous. Target: the survey should read fewer than ~10 source files directly. Keep the survey summary under ~150 lines. (No graph available → fall back to a subagent crawl.)

2. **Extract the current API contract — graph-first.**
   - Query the graph for route/endpoint/handler nodes and their request/response schema neighbors; use the result as the endpoint inventory.
   - Read only the route/handler files the graph identifies (add them to `.adlc/read-targets.json`) to fill in shapes the graph can't provide — status codes, validation, auth middleware.
   - If an OpenAPI/GraphQL/proto spec already exists: treat it as the baseline, but diff it against the graph's endpoint inventory and note drift.
   - Write `specs/000-baseline/api/openapi.yaml` describing what the code ACTUALLY does today. Mark fields known only via INFERRED edges with `x-adlc-uncertain: true` rather than presenting them as verified.

3. **Run the 12-factor audit.** Launch the `twelve-factor-auditor` subagent on the repo. Pass it the graph's pointers (config access nodes, logging nodes, session/state nodes, entry points) so its greps are targeted rather than repo-wide. It returns a scored report (factor-by-factor: pass / partial / fail with file:line evidence). Save it to `specs/000-baseline/twelve-factor-audit.md`.

4. **Write the as-built spec.** Create `specs/000-baseline/spec.md`:
   - What the system does (user-facing behaviors, in EARS form where possible)
   - Known invariants that must not break
   - Tech debt and risk areas found during survey
   - Test coverage reality (what is and is not protected by tests)

5. **Update state.** Set `baseline.status = done` in `.adlc/state.json`.

6. **STOP for human review.** Present: the audit score, the extracted API surface (path count, drift found), and the top 5 risk areas. Ask the human to confirm the baseline is accurate before any new feature work. Record approval in state.json only on explicit confirmation.

## Rules

- Never "fix" anything during baseline. This phase is read-only with respect to application code.
- Delta discipline: all future specs for this repo describe CHANGES relative to `specs/000-baseline/`, and must list which baseline behaviors they modify, which they must preserve, and which they remove.
- If the repo is too large to fully survey, baseline only the area the user intends to change, and say so explicitly in spec.md under "Scope of baseline".
