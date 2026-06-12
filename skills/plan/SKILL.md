---
name: plan
description: Turn an approved spec and API contract into a technical plan — architecture, stack choices, data model, and constraints. Use whenever the user asks for a technical plan, architecture, design doc, data model, or "how should we build this" after a spec exists. Mandatory between /adlc:design-api and /adlc:tasks.
---

# /adlc:plan — The HOW

Entry check: spec approved; design-api approved or skipped-with-justification.

## Steps

1. Write `specs/NNN-feature/plan.md` from `${CLAUDE_PLUGIN_ROOT}/templates/plan-template.md`:
   - **Impact analysis (graph-first)**: query the knowledge graph for the components this feature touches, their 1–2 hop neighbors, and the communities they belong to. That neighbor set IS the blast radius — list it in the plan. Read source files only for components where the design decision actually hinges on implementation detail; EXTRACTED edges suffice for the rest.
   - **Architecture**: components, boundaries, request/data flow. Brownfield: what changes vs baseline, what's untouched (justified by the graph's blast radius, not guesswork).
   - **Stack decisions**: each non-obvious choice gets one line of rationale and an entry in `specs/decisions.md` (date, decision, alternatives considered, why).
   - **Data model**: entities, fields, relations, migration plan. Migrations are automatically gate-flagged in the next phase.
   - **12-factor mapping**: a short table — for each constitution article that this feature touches, how the plan satisfies it (e.g. III. Config → "new vars: STRIPE_KEY, read via env, documented in .env.example").
   - **Test strategy**: which EARS IDs are covered by unit / integration / contract tests; what the Ralph loop will run each iteration (the exact commands).
   - **Risks**: top 3–5, each with a mitigation or a gate.
2. **Cross-check**: every EARS requirement ID from spec.md must appear somewhere in the plan's test strategy. Every endpoint in openapi.yaml must map to a component. List any orphans explicitly rather than hiding them.
3. **Review**: launch `spec-reviewer` with spec.md + plan.md + constitution.md to catch contradictions and constitution violations.
4. Update state.json, STOP, present plan summary + decision log entries + risk table for human approval.

## Rules

- Prefer boring technology. New-dependency budget: each new runtime dependency needs a rationale line; "I felt like it" doesn't count.
- The plan must be executable by an agent with fresh context: someone who has read ONLY constitution.md, spec.md, openapi.yaml, and plan.md should be able to implement without asking questions. That is the bar.
