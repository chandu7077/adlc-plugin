---
name: ship
description: Final packaging and delivery — changelog, docs sync, PR creation, and spec/state cleanup. Use whenever verification has passed and the user wants to ship, release, open a PR, merge, or close out a feature. Requires /adlc:verify to have passed.
disable-model-invocation: true
---

# /adlc:ship — Deliver

Entry check (hard): `.adlc/verified` exists and matches current HEAD lineage. If not, refuse and route to /adlc:verify.

## Steps

1. **Docs sync**: update README/API docs to match openapi.yaml; copy the final contract to the repo's canonical spec location (e.g. `api/openapi.yaml`) so the shipped spec IS the repo spec. Brownfield: update `specs/000-baseline/` to the new as-built state so the next feature deltas against reality.
2. **Changelog**: generate from the task commits (one bullet per task, grouped by EARS requirement), noting any API version bump and migration steps for gated tasks.
3. **Final contract gate**: run `${CLAUDE_PLUGIN_ROOT}/hooks/precommit-contract.sh check` one last time against the published baseline contract.
4. **PR**: push the branch and open a PR (gh CLI if available). PR body = spec summary, traceability matrix from verify, verification report link, breaking-change statement (explicitly "none" if none), and the list of human-approved gates with who approved.
5. **Close out**: mark ship done in state.json, append a closing entry to specs/decisions.md (shipped SHA, date), and clear `active_feature`.

## Rules

- Never force-push, never merge without the human's explicit go, never ship with open verification findings (waived findings must cite their decisions.md entry in the PR body).
