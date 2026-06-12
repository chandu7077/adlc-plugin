---
name: implement
description: Autonomous Ralph-loop implementation — one task per iteration, tests must pass, commit, repeat until all tasks done. Use whenever the user says implement, build it, start the loop, run Ralph, go AFK, or wants autonomous execution of an approved task list. Requires tasks.json approved by a human first.
disable-model-invocation: true
---

# /adlc:implement — The Ralph loop

Entry check (hard): `tasks` phase has `"approved": true` in `.adlc/state.json`. If not, refuse and route to /adlc:tasks. Never start the loop on an unapproved task list.

## Start the loop

1. Confirm working tree is clean (`git status`); commit or stash leftovers first.
2. Create `.adlc/ralph.json`:

```json
{
  "active": true,
  "feature": "NNN-feature-name",
  "iteration": 0,
  "max_iterations": 30,
  "started": "<ISO timestamp>"
}
```

Ask the user for `max_iterations` if they didn't specify (default 30). The Stop hook reads this file: while active and tasks remain, it blocks session exit and re-feeds the iteration protocol. `--max-iterations` is the primary safety net; the completion promise is secondary.

3. Begin iteration 1.

## Iteration protocol (repeat every iteration — the Stop hook will echo this back)

1. **Read the canon directly** (small, source of truth): constitution.md, spec.md, plan.md, api/openapi.yaml, tasks.json, and the last ~30 lines of progress.md. Trust the files over anything you remember from earlier iterations.
2. **Select exactly ONE task**: the first task with `done: false`, in order.
   - If it has `"gate": true` and `.adlc/gate-approvals.json` doesn't list its id: set `ralph.json.active = false`, write a journal entry explaining the pending gate, and STOP with a clear human request ("T-007 is gated: DB migration. Review and reply 'approve T-007' to continue."). When the human approves, append the id to `.adlc/gate-approvals.json` and restart the loop.
3. **Scope code context via the graph** (when graph.enabled): write the task's `files` hints into `.adlc/read-targets.json`, query the graphify MCP tools for the task's components and 1-hop neighbors, and add what's genuinely needed. Read ONLY read-target files; confirm any `?`-marked (INFERRED) hint against the file before relying on it. Files you will edit must be read directly. Do not grep/crawl the repo for what the graph already knows.
4. **Implement it fully** — no stubs, no TODOs, no commented-out code. Code conforms to openapi.yaml; if the contract seems wrong, do NOT edit it — journal the issue, mark the task `"blocked": "contract question"`, and move to the next task.
5. **Verify**: run the task's `verify` commands plus the repo's standard test/lint/typecheck. All must pass. If failing after honest attempts, journal what you tried, leave the task not-done, and end the iteration (fresh context often fixes what a polluted context can't).
6. **Record**: set `done: true` in tasks.json, append to progress.md (iteration #, task id, what changed, surprises, anything the next iteration must know).
7. **Commit, then refresh the graph**: one commit per task — `feat(T-001): <description>`. Never batch tasks into one commit. After committing, run an incremental graphify refresh and update `graph.head_sha` in state.json, and reset `.adlc/offtarget-count` and `.adlc/read-targets.json` for the next iteration.
8. **End the turn.** The Stop hook decides whether the loop continues.

## Completion

When zero tasks remain with `done: false`:
- Set `ralph.json.active = false`.
- Output the completion promise exactly: `<promise>ADLC_TASKS_COMPLETE</promise>`
- Tell the user the loop is done and route to /adlc:verify.

## Loop hygiene rules

- ONE task per iteration. Always. Even if the next one looks trivial.
- Never weaken a test, delete an assertion, or relax the constitution to get green. That's a blocked task + journal entry, not a workaround.
- If the same task fails 3 iterations in a row, mark it `"blocked"`, journal the attempts, and continue with the next unblocked task; surface all blocked tasks at completion.
- progress.md is the loop's memory. Write it like a note to a competent stranger — because that's exactly what the next iteration is.
