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
next: Retire, open the pull request, run finish, merge
---

## Goal

`review` must not miss a verifier re-pass, nor hide the fix from it, because
the branch has more than one workstream record or moved one (issue 1077).

## Decisions

- A1: confirmed — the cases Acceptance marks FAILS red under origin/main's
  `joharness.sh` with this branch's `review`, `feedback` and `upstream` topics
  (043550fd, 2026-12-25), and pass on the fixed one.
- A2: confirmed — with either write's own commit in place of the `merge-base`,
  the new parallel-write case reds.
- A3: confirmed — the set is built; no rule tells an inherited record apart.
- A4: confirmed — `review`, `feedback`, `upstream` topics all green with it.
- A replacement counts as superseding only when `fb_added` names it: main's own
  next record, merged in with main's retire, would else hide a debt.
- `rp_carried`, two requirements in conflict over four passes: a rename in
  several commits must be clearable under the living name, and two dropped
  records must never excuse each other. One rule holds both: another record,
  read or superseded, held the bullets at the LAST removal or at any commit
  since. Last removals are ordered, so of two removed records only the earlier is
  excused. A record nobody reads never answers: the debt would vanish.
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
- r17: (verifier) pass over 043550fd..a5fd5900: 7 findings (no change)
- r10: (verifier) `ci` red on shellcheck SC2015, same as r9 (fixed)
- r11: (verifier) two dropped copies could excuse each other through a stale clone's edit, hiding the debt (fixed: `rp_carried` reads the removal, case added)
- r12: (verifier) a finding reworded after a rename in two commits left a debt its pass did not clear (fixed: same rule, case added)
- r13: (verifier) a two-commit rename whose copy itself rewords the finding owes under the old name too (wontfix: not told apart from a second record's own r1, and that miss costs more)
- r14: (verifier) the Notes-bullet case stayed green with the old line lookup (fixed: parallel case added, reds with it)
- r15: (verifier) the A1 count named no command and was wrong (fixed)
- r16: (verifier) `rp_carried` and the record name on the owed line were beyond the plan (fixed: both in the plan)
- r18: (verifier) pass over a5fd5900..dfe03166: 3 findings (no change)
- r19: (verifier) the new name added first, the finding a commit later: the old name still owed (fixed: every version since the removal is read, case added)
- r20: (verifier) a second rename that rewords the finding revived the first name's debt (fixed: superseded records are read too, case added)
- r21: (verifier) a bullet deleted from the living copy leaves no debt (no change: a single record's deleted bullet never did)
- r22: (verifier) pass over dfe03166..6e3c7c4b: 5 findings (no change)
- r23: (verifier) a finding moved, then deleted or lost in a second rename with no pass, owes nothing (wontfix: same answer as a record that never moved, r5 and r21; written in the plan and the code)
- r24: (verifier) two sentences of Decisions were wrong or stale (fixed)
- r25: (verifier) the picked record among `rp_carried`'s candidates had no test (fixed: dropped, `fb_added` alone)
- r26: (verifier) one `git show` per later commit and record, the verifier timed `review` at 2.4 s against 1.1 s, 60 commits and 4 records, 2026-12-25 (no change: only for a removed record that owes)
- r27: (verifier) pass over 6e3c7c4b..07dbf490: 4 findings (no change)
- r28: (verifier) r25 was wrong: the pick can be an inherited record, and a finding moved there and passed still owed (fixed: r25 undone, the reason written, cases added)
- r29: (verifier) Decisions named the wrong candidates, r26 no source (fixed)
- r30: (verifier) a finding moved into an inherited record beside the branch's own, passed there, still owes (wontfix: that record is not read, so excusing it would hide an unpassed move)
- r31: (verifier) pass over 07dbf490..716e1338: 2 findings (no change)
- r32: (verifier) an inherited pick renamed and reworded in one commit: a debt moved into it still owes under the first name (wontfix: owes too much, never too little; "superseded" there means one the range added)
- r33: (verifier) a debt passed in an inherited pick owes again once the branch adds a record of its own (wontfix: r30's rule, that record is no longer read)

## Blockers

None.

## Where to look

- `joharness.sh:review_repass_owed` — the owed line.
- `joharness.sh:fb_workstream_at` — the one-record pick.
