---
name: verify
description: Independent verification of completed implementation by reviewer subagents — full test suite, contract conformance, 12-factor compliance, code review, and EARS requirement traceability. Use whenever the Ralph loop finishes, the user asks to verify, review, audit, or QA the implementation, or before shipping. Mandatory between /adlc:implement and /adlc:ship.
---

# /adlc:verify — Independent verification

Entry check: implement complete (or user explicitly requests early verification). The agent that wrote the code does not grade its own homework — verification runs in fresh subagent contexts.

## Steps

1. **Full suite**: run the complete test, lint, and typecheck commands from plan.md on the final state (not per-task — the whole thing, together).
2. **Contract conformance**: start the implementation (or test server) and run the contract tests from /adlc:design-api (Schemathesis/Dredd) against it. Every divergence between code and openapi.yaml is a finding — and the fix direction is "change the code," unless a human re-opens the contract.
3. **Spawn reviewers in parallel** (fresh contexts), each scoped via the graph when available: review scope = changed files (`git diff --name-only <start>..HEAD`) plus their 1-hop knowledge-graph neighbors — not the whole repo. The graph scopes WHERE to look; verdicts rest on files: any blocker-level finding must cite evidence read from the actual file, and no finding or all-clear may rest on an INFERRED/AMBIGUOUS edge.
   - `code-reviewer` — diff between the implement-phase start commit and HEAD: correctness, security, error handling, no stubs/TODOs, test honesty (no weakened assertions).
   - `twelve-factor-auditor` — compliance vs constitution.md across the graph-scoped set (full repo if no graph); brownfield: compare against the baseline audit (must not regress).
   - `api-contract-guardian` — final openapi.yaml vs implementation; brownfield: breaking-change check vs baseline contract.
4. **Traceability matrix**: every EARS ID → task(s) → test(s) → pass/fail. Any requirement without a passing test is NOT done, regardless of what tasks.json says.
5. **Verdict**:
   - All green → write `.adlc/verified` containing the commit SHA + timestamp, update state.json, present the verification report, and STOP for human approval to /adlc:ship.
   - Findings → write them to `specs/NNN-feature/verification-findings.md` as new fix tasks (same schema as tasks.json), append them to tasks.json with `done: false`, and offer to re-run /adlc:implement on just those. Do not write `.adlc/verified`.

## Rules

- Verification findings are facts to fix, not negotiations. The only way to dismiss a finding is an explicit human waiver logged in specs/decisions.md.
- Never edit tests or the contract during verify to make findings disappear.
