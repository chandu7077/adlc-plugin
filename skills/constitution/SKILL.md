---
name: constitution
description: Create or update the project constitution — the immutable principles every spec, plan, and line of code must obey, including the twelve 12-factor-app rules, API-spec-first rules, and testing rules. Use whenever the user starts a new ADLC project, asks about project principles, coding standards, governance rules, "constitution", or asks to make 12-factor compliance mandatory.
---

# /adlc:constitution — Establish immutable project principles

The constitution is the persistent contract between humans and agents. Every later phase is checked against it; the spec-reviewer and twelve-factor-auditor subagents cite it by article number.

## Steps

1. Copy `${CLAUDE_PLUGIN_ROOT}/templates/constitution.md` to the repo root as `constitution.md` if it doesn't exist.
2. Walk through it with the user and tailor:
   - Stack-specific bindings (e.g. "config via env" → which env loader; "logs to stdout" → which logger)
   - Which 12-factor articles are NON-NEGOTIABLE vs ASPIRATIONAL for this project (brownfield repos often need a remediation path; cite the baseline audit if one exists)
   - Test policy: minimum coverage for new code, contract-test requirement, what "done" means
   - API policy: OpenAPI 3.1 first, no breaking changes without a major-version spec bump, error format (RFC 9457 problem+json recommended)
3. Keep it under ~120 lines. A constitution nobody reads governs nothing.
4. Update `.adlc/state.json` and STOP for explicit human approval before /adlc:specify.

## Rules

- The constitution may only be changed in this phase, by explicit human decision, recorded as an entry in `specs/decisions.md`.
- Never weaken an article mid-implementation to make a failing task pass. If a task conflicts with the constitution, the task pauses and the human decides.
