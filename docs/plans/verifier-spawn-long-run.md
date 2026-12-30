---
plan: verifier-spawn-long-run
urgency: normal
agent: sonnet
effort: medium
needs: none
requirement: none
serves: all
issue: none
scope: shared:joharness.sh, shared:.agents/harness/selftest/review.sh
---

## Goal

A manager must not be killed as stalled while its verifier runs. Branch
`manage/nonascii-unretired-file` (2026-12-24, issue 1039) pushed its fix at
07:27, spawned a foreground verifier at 07:36 that ran the checks itself until
08:12, then ran `ci` again, and was killed for silence with no pull request.
`manager-reference.md` § Long run covers this (`next: running <N>m: ...`), but
nothing names it at the moment a verifier is about to be spawned.

## Scope

- `joharness.sh` — where `review` prints `verifier: spawn
  .claude/agents/verifier.md`, print one more instruction right under it:
  before the spawn, set `next: running <N>m: verifier, ...`, commit and push
  (`.agents/docs/manager-reference.md`, Long run). Fixed text; no timing is
  measured and nothing turns red.
- `.agents/harness/selftest/review.sh` — one case beside `and says what makes
  it worth spawning` asserting the new text.

## Assumptions

- A1: `ci` prints the review stage only under `JOHARNESS_REVIEW=on`;
  `./joharness.sh review` always prints it, and Loop step 5 names that command —
  evidence: `joharness.sh:cmd_review`, the `review_on` branch in `ci` —
  confidence: high
- A2: no open plan or issue covers it — evidence: `docs/plans/` on origin/main
  holds only `RETIRED.md`, and no issue was open on 2026-12-30 — confidence: high

## Out of scope

- A hook on the Agent tool: `.claude/settings.json` is a core path.
- Changing `JOHARNESS_STALL_MINUTES`, the kill procedure or `dispatch`.
- Checking that the declaration was made.

## Acceptance

- The new case fails with `joharness.sh` from `origin/main` and passes with the
  change.
- `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — 0 failed. `joharness.sh` ships to consumers;
  `./joharness.sh review` there prints the line.

## Escape

1. **Entry** — not bisected: the line never existed; § Long run was written for
   the manager's own commands.
2. **Gate** — none runs before a spawn; the orchestrator's stall window reads
   pushes only, and passed exactly as written.
3. **Route** — this repo owns `joharness.sh`: this plan.

## Where to look

- `joharness.sh:review_recipe` — the review stage the verifier line sits in.
- `.agents/docs/manager-reference.md` — `## Long run`.

## Traps

- A test for a fix must FAIL without it.
- NEVER skip, disable or quarantine a test to get green.
