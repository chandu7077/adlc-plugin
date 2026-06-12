# Project Constitution

> Immutable principles. Changed only via /adlc:constitution with explicit human approval, logged in specs/decisions.md. Reviewers cite violations by article number.

## Part A — The Twelve Factors (12factor.net)

| # | Article | Rule (tailor the binding per stack) | Status |
|---|---------|--------------------------------------|--------|
| I | Codebase | One codebase in version control, many deploys | NON-NEGOTIABLE |
| II | Dependencies | Explicitly declared and isolated (manifest + lockfile; no system packages) | NON-NEGOTIABLE |
| III | Config | All config in the environment. Zero credentials, hostnames, or service URLs in code. `.env.example` documents every variable | NON-NEGOTIABLE |
| IV | Backing services | DBs, queues, caches, mail are attached resources, swappable via config URL | NON-NEGOTIABLE |
| V | Build, release, run | Strictly separated stages; releases are immutable | NON-NEGOTIABLE |
| VI | Processes | Stateless processes. No sticky sessions, no local-disk durable state | NON-NEGOTIABLE |
| VII | Port binding | App exports services by binding a configurable port | NON-NEGOTIABLE |
| VIII | Concurrency | Scale out via the process model; no global mutable state preventing it | ASPIRATIONAL→ |
| IX | Disposability | Fast startup, graceful SIGTERM shutdown, idempotent jobs | NON-NEGOTIABLE |
| X | Dev/prod parity | Same backing service types in dev/staging/prod | ASPIRATIONAL→ |
| XI | Logs | Event streams to stdout/stderr only; no in-app log files or rotation | NON-NEGOTIABLE |
| XII | Admin processes | Migrations and one-offs run as one-off processes from the codebase | NON-NEGOTIABLE |

> Brownfield: articles marked ASPIRATIONAL may carry a remediation deadline instead of immediate compliance — but must never regress below the baseline audit score.

## Part B — API-Spec-First

- B1. The OpenAPI 3.1 spec is authored, linted, and human-approved BEFORE implementation. Code conforms to spec; the spec is never silently edited to match code.
- B2. Breaking changes require a version strategy (path or header versioning) or an explicit human waiver in specs/decisions.md.
- B3. All errors use RFC 9457 `application/problem+json`. <!-- or replace with project format -->
- B4. Every operation declares auth, examples, and maps to spec requirement IDs via `x-adlc-requirements`.

## Part C — Quality Gates

- C1. Every EARS requirement has at least one automated test referencing its FR-id. No passing test, no done.
- C2. New code: ≥ <N>% line coverage. <!-- set N -->
- C3. Tests are never weakened, skipped, or deleted to achieve green. Doing so is a blocker finding.
- C4. One task = one commit. Conventional commits referencing the task id.
- C5. Gated tasks (migrations, auth, payments, data deletion, major dep bumps) require recorded human approval before execution.

## Part D — Agent Conduct

- D1. Files over memory: agents re-read spec/plan/tasks/progress at the start of every iteration.
- D2. No stubs, TODOs, or commented-out code in deliverables.
- D3. When blocked or in conflict with this constitution: stop, journal, ask. Never improvise around a principle.
