---
plan: retire-outcome-trailer-paragraph
urgency: normal
agent: sonnet
effort: medium
needs: none
requirement: none
serves: all
issue: 871
scope: joharness.sh, .agents/harness/selftest/retire-outcome.sh, .agents/docs/manager-reference.md, .agents/docs/plans.md
---

## Goal

A retire commit whose `Outcome:` line sits outside the final trailer paragraph reads as "no Outcome: trailer" and is caught only by `finish`, after the push (PR #868, replaced by #869). `ci` should say what is wrong, and the manager's step-7 text should show the commit shape so it is right before the push.

## Scope

- `joharness.sh:lint_retire_outcome` — when the trailer read is empty but the commit body has a line matching `^Outcome:`, print `<sha>: Outcome: line is not in the final trailer paragraph (put it with Co-Authored-By)` and count it bad, in place of the generic message.
- `.agents/harness/selftest/retire-outcome.sh` — one case: a temp-repo retire commit with `Outcome: shipped` in its own paragraph above the attribution lines; `lint_retire_outcome` must print the new message.
- `.agents/docs/manager-reference.md` (§ near line 106) and `.agents/docs/plans.md` (Lifecycle, Done, near line 212) — show the commit message shape: `Outcome:` in the SAME paragraph as `Co-Authored-By` / `Claude-Session`.

## Assumptions

- A1: the lint reads trailers via `%(trailers:key=Outcome…)`, which sees only the final paragraph — evidence: `joharness.sh:lint_retire_outcome` — confidence: high
- A2: `ci` stage `retire outcome` runs on the branch before push when a manager runs `ci` after the retire commit — evidence: `joharness.sh:794` — confidence: medium (check the step-7 order in `.agents/harness/AGENTS.md`)

## Out of scope

- Changing the Outcome rules (shipped|no-op) — only the diagnosis and the doc shape.
- A new pre-push hook — the manager text names `ci` after the retire commit; no core path (`.github`, `.claude/settings.json`) is touched.

## Acceptance

- The new selftest case passes: `./joharness.sh selftest` — 0 failed.
- On a scratch commit with a stray-paragraph `Outcome:` line, `./joharness.sh ci` prints the `not in the final trailer paragraph` line.
- `./joharness.sh ci` — `ci: pass`; this SHIPS: a consumer runs the same `retire outcome` stage via its own `./joharness.sh ci` after sync.
- `./joharness.sh verify` — 0 failed.

## Escape

- Entry: a manager wrote `Outcome:` in its own paragraph; nothing checked the commit before the push.
- Gate: `lint_retire_outcome` now names the cause; the doc shows the shape and says to run `ci` after the retire commit, before the push.
- Route: manager step 7 order (retire commit, `ci`, push).

## Where to look

- `joharness.sh:lint_retire_outcome` (line ~9953).
- `.agents/docs/manager-reference.md:106`, `.agents/docs/plans.md:212`.

## Traps

- Never force-push a pushed branch: the fix is detection before the push, not repair after.
- `manager-reference.md` has a reading budget: keep the added text short (`.agents/harness/selftest/reading-budget.sh`).
