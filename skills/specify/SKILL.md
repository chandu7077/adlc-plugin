---
name: specify
description: Write the feature specification (WHAT and WHY, no tech stack) with EARS-format acceptance criteria. Use whenever the user describes a feature to build, wants a PRD, a spec, requirements, user stories, or acceptance criteria — even if they just say "I want to add X to the app". This is the mandatory first feature phase after the constitution exists.
---

# /adlc:specify — Write the spec (WHAT + WHY)

Entry check: constitution approved in `.adlc/state.json`. For brownfield repos, baseline approved.

## Steps

1. Create the feature directory: `specs/NNN-short-name/` (next sequential number). Set it as `active_feature` in state.json.
2. Interview the user briefly if intent is ambiguous: who is the user, what problem, what does success look like, what is explicitly OUT of scope. Don't interrogate — 2–4 questions max, then draft.
3. Write `spec.md` from `${CLAUDE_PLUGIN_ROOT}/templates/spec-template.md`. Hard rules:
   - **No tech stack, no architecture, no library names.** Those belong in plan.md. If the user volunteers them, record them under "Constraints handed down" and move on.
   - **Every functional requirement in EARS form** (see below).
   - **Brownfield delta section**: behaviors preserved / modified / removed, referencing `specs/000-baseline/spec.md`.
   - Mark anything you're unsure about `[NEEDS CLARIFICATION: question]` rather than inventing an answer.
4. **Review.** Launch the `spec-reviewer` subagent on spec.md + constitution.md. Apply its findings or log disagreement in the spec's "Review notes".
5. Update state.json, then STOP and present the spec for human approval. List the `[NEEDS CLARIFICATION]` items first — they must be resolved before approval.

## EARS quick reference (use these five patterns)

- **Ubiquitous**: "The system shall `<response>`."
- **Event-driven**: "WHEN `<trigger>`, the system shall `<response>`."
- **State-driven**: "WHILE `<state>`, the system shall `<response>`."
- **Optional feature**: "WHERE `<feature is enabled>`, the system shall `<response>`."
- **Unwanted behavior**: "IF `<undesired condition>`, THEN the system shall `<response>`."

Each EARS line gets a stable ID (`FR-001`, `FR-002`, ...). Tasks and tests will reference these IDs — that's what makes "done" objective later.
