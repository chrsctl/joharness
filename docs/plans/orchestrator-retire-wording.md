---
plan: orchestrator-retire-wording
urgency: normal
agent: sonnet
effort: medium
needs: orchestrator-md-headroom
requirement: none
serves: all
issue: 876
scope: shared:joharness.sh, README.md, .agents/docs/orchestrated.md, .agents/docs/orchestrator-reference.md, .agents/harness/selftest/orchestrated.sh
---

## Goal

Fix three wording defects from the owed re-pass of PR #869 (issue #876): an ambiguous "first" in § RETIRE, three descriptions with the retire/spawn order reversed, and selftest needles that check wording, not placement.

## Scope

- `.agents/docs/orchestrator-reference.md` § RETIRE intro (line ~667): reword "A step below that ends the turn runs Retire stalled (end of this section) first." to say it runs after the step's report and arm, before ending the turn.
- `joharness.sh` conf line `JOHARNESS_ORCHESTRATOR_PASSES`, `.agents/docs/orchestrated.md` knob row, `README.md` Keeper paragraph (line ~53): reword to "retires itself and starts its own successor" (§ RETIRE retitles at step 3, before `create_session` at step 4).
- `.agents/harness/selftest/orchestrated.sh`: update the needle for the reworded intro line; scope the "Retire stalled" and "`retire-reported=` goes" needles to the `retire_sec` extract (built ~line 255) in place of `$reffold`; fix the label "one-spawner rule spells" for them.

## Assumptions

- A1: § RETIRE retitles (step 3) before `create_session` (step 4), pinned by the selftest — evidence: `orchestrated.sh` `retitle_ln`/`spawn_ln` — confidence: high
- A2: the needle for the intro sentence is in the `reffold` list — evidence: `orchestrated.sh` ~line 464 — confidence: high

## Out of scope

- Any change to RETIRE behaviour; wording and test scoping only.
- Lineage-cap behaviour (#867, decided: keep today's).

## Acceptance

- `./joharness.sh selftest` — 0 failed.
- Moving the "`retire-reported=` goes" text out of § RETIRE in a scratch copy makes the selftest fail.
- `grep -n "before it starts its own successor" joharness.sh .agents/docs/orchestrated.md` — no output.
- `./joharness.sh ci` — `ci: pass`; `./joharness.sh verify` — 0 failed.

## Where to look

- `.agents/docs/orchestrator-reference.md` § RETIRE.
- `.agents/harness/selftest/orchestrated.sh` lines ~255 and ~440–480.

## Traps

- `orchestrator-reference.md` and `orchestrator.md` have size bounds (plan `orchestrator-md-headroom`): the reword must not grow the file past its bound.
- Plan `verifier-repass-owed` also touches `joharness.sh` and the selftest folder; separate regions.
- Edit nothing under `./joharness.sh protocol-paths`.
