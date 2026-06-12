# Plan: <feature name>            <!-- specs/NNN-feature/plan.md -->

Inputs: spec.md (approved), api/openapi.yaml (approved), constitution.md

## 1. Architecture
<components, boundaries, request/data flow. Brownfield: changed vs untouched vs baseline.>

## 2. Stack Decisions
| Decision | Choice | Rationale (1 line) | decisions.md ref |
|----------|--------|--------------------|------------------|

## 3. Data Model
<entities, fields, relations. Migration plan — migrations become gated tasks.>

## 4. 12-Factor Mapping
| Article touched | How this plan satisfies it |
|-----------------|----------------------------|
| III Config | new env vars: ...; added to .env.example |
| XI Logs | ... |

## 5. Test Strategy (the Ralph loop's oracle)
- Commands run every iteration: `<test>`, `<lint>`, `<typecheck>`
- Contract tests: `<schemathesis/dredd command>` against `<url>`
- Coverage of requirements:
| FR/NFR id | Test level (unit/integration/contract) | Where |
|-----------|----------------------------------------|-------|

## 6. Risks & Gates
| Risk | Mitigation or gate |
|------|--------------------|

## 7. Fresh-Context Check
<Could an agent that has read ONLY constitution+spec+contract+this plan implement without questions? List anything still ambiguous.>
