---
name: tasks
description: Break an approved plan into small, ordered, independently verifiable tasks sized for one Ralph-loop iteration each, with risk gates marked. Use whenever the user asks to create tasks, a task list, work breakdown, backlog, or to prepare for autonomous implementation. Mandatory between /adlc:plan and /adlc:implement.
---

# /adlc:tasks — Work units sized for one context window

Entry check: plan approved.

## Steps

1. Write `specs/NNN-feature/tasks.json` following `${CLAUDE_PLUGIN_ROOT}/templates/tasks.schema.json`. Per task:
   - `id`: stable (`T-001`...), `description`: one clear deliverable
   - `requirements`: EARS IDs it satisfies
   - `verify`: the EXACT commands that prove it done (test command, lint, contract test). No verifiable command → not a valid task; rewrite it until it has one.
   - `files`: graph-derived hints — query the knowledge graph for where this task's requirements live (components + immediate neighbors) and record the file paths. This seeds `.adlc/read-targets.json` each Ralph iteration so the loop navigates by map, not by search. Mark hints that rest on INFERRED edges with a trailing `?` so the iteration knows to confirm them.
   - `gate`: `true` for risky items — DB migrations, auth/authz changes, payment paths, data deletion, dependency major bumps, anything touching production config. Gated tasks pause the Ralph loop for human sign-off.
   - `done`: `false`
2. **Sizing rule**: each task must be completable in ONE fresh-context iteration — roughly "one focused PR of < ~300 changed lines". Split anything bigger. Order by dependency; tests-first tasks precede their implementation tasks where the plan calls for TDD.
3. **Coverage check**: every EARS ID appears in at least one task's `requirements`; every endpoint in openapi.yaml is implemented and contract-tested by some task. Print the coverage matrix.
4. Initialize `specs/NNN-feature/progress.md` from the template (empty journal).
5. Update state.json, STOP, present the task table (id, description, verify, gate) + coverage matrix for human approval. This is the LAST human gate before autonomous implementation — say so explicitly.
