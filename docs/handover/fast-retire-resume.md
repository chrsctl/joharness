---
workstream: fast-retire-resume
status: in-progress
branch: claude/fast-retire-resume
pr: none
plan: fast
issue: none
session: https://claude.ai/code/session_01J1YMK7RCjvov14f8JGT3bz
agent: haiku
updated: 2026-12-04
next: Open the PR, then finish and merge
---

## Goal

A merged fast-lane fix for a `defect:` park did not RESUME the parked
branch: RESUME read only a retired plan naming #<n>, and a fast lane has
none. Seen in a consumer on 2026-12-04: a fast-lane fix for a blocking defect
merged and closed its issue, but dispatch still printed `no plan names #<n>
yet` and the parked branch waited for RECHECK's clock.

## Decisions

- The signal is the fast-lane workstream file itself (`plan: fast`, `issue:
  <n>`), deleted on the second side of a first-parent merge after the block:
  git alone, no GitHub read. The base's first-parent diff cannot show it,
  because the branch adds and deletes the file.
- Only `plan: fast` files count: an ordinary claim's `issue:` is retired with
  its plan, which the existing walk already reads.

## Review

- r1: (verifier) a deletion inside a merge commit on the side is missed (no change: such a file was on the base, so the stricter rule below counts it as a sweep, not a fix)
- r2: (verifier) octopus merges read only the second parent (fixed: every parent past the first)
- r3: (verifier) a merge sweeping a stale fast claim off the base RESUMEs with no fix (fixed: the file must be on neither the merge's first parent nor the merge; selftest case)
- r4: (verifier) a fast file naming an issue list counts (fixed: one number, issue_verdict, as a claim carries)
- r5: (verifier) a small fast file moved under 90% similarity reads as a delete (fixed: a moved file still exists at the merge, so dsf_holds refuses it)
- r6: (verifier) a nested docs/handover/<dir>/x.md counts (fixed: top-level names only, README/TEMPLATE/RETIRED excluded; selftest case)
- r7: (verifier) delete then re-add on the side counts (fixed: the re-added file is at the merge)
- r8: (verifier) one `git log` per merge, per parked row, even when named (fixed: asked only when nothing names #<n> and no plan retired; memo per merge for the dispatch)
- r9: (verifier) fast-lane bounds not checked here (wontfix: `ci`'s fast lane stage reds them before finish; dispatch does not re-lint)
- r10: (verifier) squash or direct push shows nothing (no change: merge-commit method only; stated in the doc and comment, RECHECK still runs)
- r11: (verifier) a failed read is silent (no change: every failure is no RESUME, the same fail-closed as the plan walk)
- r12: (verifier) committer-time skew (no change: same exposure as the plan walk)
- r13: (verifier) the negative case had no presence check; stale and nested cases missing (fixed)
- r14: (verifier) the spawn prompt summarised the change and a focus list, against subagents.md (no change: recorded; the findings stand on their own runs)

## Blockers

None.

## Where to look

- `joharness.sh:ds_fast_retire`, called from `dispatch_defect_state`.
- `.agents/harness/selftest/dispatch-park.sh` — the `dffast` cases.
