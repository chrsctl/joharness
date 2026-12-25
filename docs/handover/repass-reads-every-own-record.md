---
workstream: repass-reads-every-own-record
status: in-progress
branch: claude/repass-reads-every-own-record
pr: none
plan: repass-reads-every-own-record
issue: 1077
session: https://claude.ai/code/session_01J1YMK5fsV99SydfbR2K3FJ
agent: opus
updated: 2026-12-25
next: Record the running verifier pass (head a5fd5900), fix, re-pass, run finish, open the pull request
---

## Goal

`review` must not miss a verifier re-pass, nor hide the fix from it, because
the branch has more than one workstream record or moved one (issue 1077).

## Decisions

- A1: confirmed — the new cases for points 1 to 4 fail on the unfixed
  `joharness.sh` (13 red, 2026-12-25), green on the fixed one.
- A2: confirmed — with either write's own commit in place of the `merge-base`,
  the new parallel-write case reds.
- A3: confirmed — the set is built; no rule tells an inherited record apart.
- A4: confirmed — `review`, `feedback`, `upstream` topics all green with it.
- A replacement counts as superseding only when `fb_added` names it: main's own
  next record, merged in with main's retire, would else hide a debt.
- A finding moved by a rename in two commits is answered for by the record that
  lived on (`rp_carried`): the removed one can take no pass line.
- The owed line names its record when several were read.

## Rejected

None yet.

## Review

- r1: (plan-checker) the `upstream` item named an edge whose fix is not canonical's (fixed: plan names a canonical path)
- r2: (plan-checker) "every record the first-parent line wrote" had two readings, `-m` reds two cases (fixed: plan names the flags)
- r3: (plan-checker) a rename in two commits left a debt no pass line could clear (fixed: `rp_carried`, cases added)
- r4: (plan-checker) main's retire and next record in one merge hid an edited inherited record's debt (fixed: `fb_added` filter, case added)
- r5: (plan-checker) a commit that removes one record and adds an unrelated one hides the first's debt (wontfix: the plan reads that as a rename, `rn-reword` needs it; same answer as before)
- r6: (plan-checker) a side's record merged in alive now owes, unsaid (fixed: plan says so, case added)
- r7: (plan-checker) the 561/0 count named no command, and A2's mutation was not spelled out (fixed: plan)
- r8: (plan-checker) fixture items named no command, some no before state (fixed: plan)
- r9: `ci` shellcheck SC2015 in `rp_carried` (fixed: a `case`)

## Blockers

None.

## Where to look

- `joharness.sh:review_repass_owed` — the owed line.
- `joharness.sh:fb_workstream_at` — the one-record pick.
