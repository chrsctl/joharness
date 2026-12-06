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

- `.agents/docs/orchestrator-reference.md` § RETIRE intro : reword "A step below that ends the turn runs Retire stalled (end of this section) first." to say: after the step's report, then Retire stalled, then the arm (which carries `retire-reported=<pass>` on its `ledger:` line), before ending the turn. Do NOT say Retire stalled runs after the arm: the key would be missing from the armed wake and every later pass would report again.
- `joharness.sh` conf line `JOHARNESS_ORCHESTRATOR_PASSES`, `.agents/docs/orchestrated.md` knob row, `README.md` Keeper paragraph : reword to "retires itself and starts its own successor" (§ RETIRE retitles at step 3, before `create_session` at step 4).
- `.agents/harness/selftest/orchestrated.sh`: update the needle for the reworded intro line; scope the "Retire stalled" and "`retire-reported=` goes" needles to a newline-folded copy of the `retire_sec` extract (the needles span line breaks; fold it as `reffold` is folded), built near `retire_sec` in place of `$reffold`; fix the label "one-spawner rule spells" for them.

## Assumptions

- A1: § RETIRE retitles (step 3) before `create_session` (step 4), pinned by the selftest — evidence: `orchestrated.sh` `retitle_ln`/`spawn_ln` — confidence: high
- A2: the needle for the intro sentence is in the `reffold` list — evidence: `orchestrated.sh` (the `reffold` needle loop) — confidence: high

## Out of scope

- Any change to RETIRE behaviour; wording and test scoping only.
- Lineage-cap behaviour (#867, decided: keep today's).

## Acceptance

- `./joharness.sh selftest` — 0 failed.
- In a scratch copy, move the sentence "`retire-reported=` goes, it is this session's own." from § RETIRE to the end of `orchestrator-reference.md`: `./joharness.sh selftest` then reports a failure naming it.
- `grep -n "before it starts its own successor\|starts its own fresh successor" joharness.sh .agents/docs/orchestrated.md README.md` — no output.
- `./joharness.sh ci` run on a consumer after sync is the same `ci` — SHIPS: `./joharness.sh selftest` there reads the same needles.
- `./joharness.sh ci` — `ci: pass`; `./joharness.sh verify` — 0 failed.

## Where to look

- `.agents/docs/orchestrator-reference.md` § RETIRE.
- `.agents/harness/selftest/orchestrated.sh`: `retire_sec`, the `reffold` needle loop labelled "one-spawner rule spells".

## Traps

- `needs: orchestrator-md-headroom` is a file-overlap order (it edits `orchestrator-reference.md` and `selftest/orchestrated.sh`, `curate` demands an order), not a result read: land after it and re-read those files.
- `orchestrator.md` has a size bound (`selftest/reading-budget.sh`); do not touch it.
- Plan `verifier-repass-owed` also edits `joharness.sh` (review code); separate regions.
- Edit nothing under `./joharness.sh protocol-paths`.
