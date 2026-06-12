---
name: design-api
description: API-spec-first contract design — write the OpenAPI 3.1 spec before any code, lint it, generate mocks and contract tests, and guard against breaking changes. Use whenever a feature exposes or changes an API (REST, webhook, internal service contract), when the user mentions OpenAPI, Swagger, API design, contracts, endpoints, or contract testing. Mandatory between /adlc:specify and /adlc:plan for any feature that touches an API surface.
---

# /adlc:design-api — The contract before the code

Entry check: spec approved. If the feature genuinely has no API surface (pure UI tweak, internal refactor), record `design-api: skipped (no API surface)` in state.json with a one-line justification and move to /adlc:plan.

## Steps

1. **Author the contract.** Write `specs/NNN-feature/api/openapi.yaml` (OpenAPI 3.1) from `${CLAUDE_PLUGIN_ROOT}/templates/openapi-skeleton.yaml`:
   - Every endpoint maps to one or more EARS requirement IDs via `x-adlc-requirements: [FR-001]` — no orphan endpoints, no unspecced requirements that need an endpoint.
   - Schemas in `components/schemas`, reused, never inlined twice.
   - Errors as RFC 9457 `application/problem+json` (or the constitution's chosen format) on every operation.
   - Auth declared in `securitySchemes` and applied per-operation.
   - Examples for every request and response body.
   - Brownfield: query the knowledge graph for existing endpoint and schema nodes adjacent to this feature before authoring anything — import baseline paths you touch from `specs/000-baseline/api/openapi.yaml`, reuse existing shapes the graph surfaces, never re-invent them. Read the underlying files only when the graph's shape detail is insufficient or the edge is INFERRED.

2. **Lint.** If `spectral` is available (`npx -y @stoplight/spectral-cli lint <spec>`), run it and fix errors. If not installed and network allows, install; otherwise self-review against the checklist in the skeleton template and note "spectral unavailable" in the design notes.

3. **Breaking-change check (brownfield).** Run `${CLAUDE_PLUGIN_ROOT}/hooks/precommit-contract.sh check <baseline-spec> <new-spec>`. Any breaking change requires either a version bump strategy in the spec or explicit human waiver logged in `specs/decisions.md`.

4. **Generate verification artifacts:**
   - Mock server command documented in `api/README.md` (e.g. `npx -y @stoplight/prism-cli mock openapi.yaml`).
   - Contract test scaffolding: a script or test file that runs Schemathesis (`schemathesis run --checks all`) or Dredd against the implementation URL. These tests are the Ralph loop's objective oracle for API tasks.

5. **Guard review.** Launch the `api-contract-guardian` subagent on the spec. Apply findings.

6. Update state.json, STOP, and present to the human: endpoint table, breaking-change report, and any open design questions. Approval required before /adlc:plan.

## Rules

- The spec is the contract. During implementation, code conforms to the spec — the spec is never silently edited to match code. Contract changes route back through this phase.
- Keep the spec valid at all times: it must pass lint before the phase can end.
