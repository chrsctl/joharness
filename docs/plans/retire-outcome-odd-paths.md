---
plan: retire-outcome-odd-paths
urgency: normal
agent: sonnet
effort: high
needs: none
requirement: none
serves: all
issue: 1000
scope: shared:joharness.sh, shared:.agents/harness/selftest/retire-outcome.sh
---

## Goal

`retire outcome` must judge a plan delete whatever its file name, and must not
print a branch's file name raw. Two points of issue 1000. Its other points:
merge ref = shipped (pull request 1013); local runs on a stacked branch = left
as they are (maintainer answered option 1 on the issue).

## Scope

- `joharness.sh:lint_retire_outcome` — list each commit's deleted plan files
  NUL-terminated (`diff-tree -z`), so a non-ASCII or quoted name is judged.
  Keep the first-match rule and the `RETIRED|TEMPLATE|README` exclusion.
- `joharness.sh:lint_retire_outcome`, `joharness.sh:retire_outcome_hint` —
  print `$code`, `$rel` and the stem through `fast_lane_show`.
- `.agents/harness/selftest/retire-outcome.sh` — one case per point.

## Assumptions

- A1: a non-ASCII plan stem is quoted by `diff-tree --name-only` and fails the `^docs/plans/` filter — evidence: scratch repo, delete `docs/plans/café.md`, output `"docs/plans/caf\303\251.md"` (2026-12-23) — confidence: high
- A2: the `no-op` message prints the code path raw — evidence: `joharness.sh:lint_retire_outcome`, `Outcome: no-op but the branch changes %s` with `"$code"` — confidence: high

## Out of scope

- Local `ci` / `finish` on a stacked branch: answered, stays measured on main.
- Other checks reading quoted names (issue 1012): not this issue.

## Acceptance

- New selftest case: a branch deleting `docs/plans/café.md` with no `Outcome:`
  trailer — output holds `with no Outcome: trailer`. FAILS without the fix.
- New selftest case: `Outcome: no-op` on a branch whose code file name holds an
  escape byte (`a<ESC>b.txt`) — output holds `the branch changes a?b.txt`, no
  escape byte. FAILS without the fix.
- New selftest case: a branch deleting a plan whose stem holds an escape byte,
  no `Outcome:` trailer — message and repair hint show `a?b`, no escape byte.
  FAILS without the fix.
- `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — 0 failed. `joharness.sh` ships to consumers.

## Where to look

- `joharness.sh:lint_retire_outcome` — the `rel=` pipeline and the printfs.
- `joharness.sh:fast_lane_show` — existing guard.
- `.agents/harness/selftest/retire-outcome.sh:roo_case` — case helper.

## Traps

- A test for a fix must FAIL without it.
- `printf-grep-q-sites` also edits `joharness.sh`: other lines, reconcile.
