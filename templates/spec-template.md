# Spec: <feature name>            <!-- specs/NNN-feature/spec.md -->

Status: draft | in-review | approved
Owner: <human>
Constitution: ../../constitution.md

## 1. Problem & Outcome (WHY)
<2–5 sentences: who hurts today, what changes when this ships, how we'll know it worked (measurable).>

## 2. Users & Scenarios
<primary user(s); 2–4 concrete scenarios in plain language.>

## 3. Functional Requirements (EARS — the contract for tests)
| ID | Requirement (one EARS pattern each) |
|----|--------------------------------------|
| FR-001 | WHEN <trigger>, the system shall <response>. |
| FR-002 | IF <undesired condition>, THEN the system shall <response>. |
| FR-003 | WHILE <state>, the system shall <response>. |

## 4. Non-Functional Requirements
| ID | Category | Requirement (measurable) |
|----|----------|--------------------------|
| NFR-001 | Performance | e.g. p95 < 300ms at 100 rps |
| NFR-002 | Security | e.g. all endpoints authenticated; PII encrypted at rest |

## 5. Out of Scope
<explicit non-goals — protects the Ralph loop from scope creep.>

## 6. Brownfield Delta (delete section if greenfield)
- Preserved behaviors (from specs/000-baseline/spec.md): ...
- Modified behaviors: ...
- Removed behaviors: ...

## 7. Constraints Handed Down
<stack/architecture constraints the user volunteered — parked here for plan.md; not requirements.>

## 8. Open Questions
- [NEEDS CLARIFICATION: ...]

## 9. Review Notes
<spec-reviewer findings + resolutions.>
