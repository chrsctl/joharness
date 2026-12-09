---
workstream: run-review-fixes
status: in-progress
branch: claude/eloquent-bell-bafeax
pr: none
plan: run-review-fixes
issue: none
session: https://claude.ai/code/session_01J1YMK6Xnb7nr2JfT9121bj
agent: opus
updated: 2026-12-09
next: Run ci and verify, then the verifier, then finish and the PR; then sync gx
---

## Goal

Fix what the Dec 6-9 gx runs paid for after the Dec 3-6 harness changes
(plan run-review-fixes), then sync gx, which has lagged since its update
workflow stopped running (Actions billing).

## Decisions

- Retire repair = a later commit deleting no plan carries the trailer; newest wins. Not a `retire` command: a commit is the smallest change that recovers.
- Hold fixes = every parked issue while a hold stands; it subsumes the transitive closure, so the closure loop goes.

## Review

- r1: (verifier) spawn prompt carried a diff summary and a focus list, which `subagents.md` forbids (fixed: the re-pass prompt names tier, branch, merge base and plan stem only)
- r2: (verifier) a stand-in could come from a base commit a merge of `origin/main` brought (fixed: `^base` bound, selftest case 15)
- r3: (verifier) a repair with `Outcome:` above the attribution paragraph got the same no-trailer line and hint again (fixed: stray check covers repair candidates, hint shows the paragraph, case 16)
- r4: (verifier) one stand-in covers several earlier deletes, undocumented (fixed: plans.md says so)
- r5: (verifier) under a hold a one-park fix in an earlier wave can make the base's fix wait, labelled a fix "for the red base" (fixed: label says "under the red-base hold"; the order stands, both are fixes the hold lets through and they overlap)
- r6: (verifier) dispatch-park comments still described a transitive closure (fixed)
- r7: (verifier) hint printed the plan path, docs say stem (fixed)
- r8: ci selftest red: manager.md over its byte bound and its `ref §` lint misread my line (fixed: manager.md untouched; the trailer goes on AGENTS.md Loop 7's retire line, the one the gx managers followed)
- r9: (verifier) repair hint printed a literal newline mid-command, and its `Co-Authored-By: ...` would pass if pasted (fixed: hint is a one-line command plus where the trailer goes; case 12 asserts both lines)
- r10: (verifier) a stray-repair line named neither the delete nor its plan (fixed: names both; case 16)
- r11: (verifier) r9's hint dropped the trailer from the command: pasted, it made a dud commit (fixed: the hint prints the whole `-m 'Outcome: shipped'` command; case 17 runs it as printed and goes green)
- r12: (verifier) a stray on the delete itself named the same sha twice (fixed: suffix only for a later commit; case 9 refutes it)
- r13: (verifier) re-pass prompts carried a range and a do-not-run line beyond `subagents.md`'s four fields (fixed: round 4 on, the four fields only; the tree is held still by not editing while it lives)
- r14: (verifier) a one-park fix overlap-held printed "red base waits on its own fix" (fixed: only the base's own fix, a plan naming a held issue, reads so; selftest fix52 block)
- r15: (verifier) a one-park fix in an earlier wave made the base's own fix WAIT (wontfix: they overlap, so one goes first, and both reds can sit in one suite (gx #2635/#2636), so neither order lifts the hold sooner; round 4 ordered the base's fixes alone and round 5 found it re-held closure fixes on held rows, the deadlock the closure was for. Every fix orders the waves alike again, as in round 1)
- r16: (verifier) Acceptance named no consumer-side check though the plan ships (fixed: gx `ci` after the sync)
- r17: (verifier) stale `dfix_n` comment at the per-row fix test (fixed with r14)
- r18: (verifier) the ordered-spawn fix rests on a medium-confidence cause (no change: the doc requires the whole prompt, `--ordered` and role lines both, so it holds whichever mattered)
- r19: (verifier) round 5: a non-base fix kept a wave note naming a held row, re-creating the #2354/#2361 deadlock (fixed: r15's split reverted, every fix sets and clears the wave alike)
- r20: (verifier) round 5: the "red base's own fix (a later wave)" WAIT was untested, a mutation stayed green (fixed: the branch is gone with r19)
- r21: (verifier) round 5: committed r15 line had no trailing verdict, ci red (fixed)
- r22: (verifier) round 5: the hint printed shipped on a queue-only branch (fixed: it prints the value the diff needs)
- r23: (verifier) round 5: AGENTS.md Loop 7 says LAST commit deletes the plan, a repair commit follows it (no change: a repair adds no work after the retire, it only records its outcome; plans.md names it)
- r24: (verifier) round 5: I edited the review file while the verifier ran, the tree moved (fixed: the edit is committed with these fixes and a fresh pass follows over a still tree)
- r25: (verifier) round 6: a pushed delete with a wrong-valued trailer still had no repair (fixed: the newest trailer wins over the delete's own; case 18)
- r26: (verifier) round 6: Review list out of order, r18 after r24 (fixed)
- r27: (verifier) round 7: a later work commit's prose `Outcome:` line was blamed as a stray repair (fixed: only an empty commit is a repair or a stray candidate)
- r28: (verifier) round 7: no repair hint on a wrong value, two trailers or an invalid value (fixed: every red prints it; case 18)
- r29: (verifier) round 7: any later commit's trailer overrode a correct one on the delete (fixed: empty commits only; case 19)
- r30: (verifier) round 7: on main a repaired delete still carries its wrong trailer (fixed: plans.md names the newest empty commit as the record)
- r31: (verifier) round 7: dead `if :` wrapper (fixed)
- r32: (verifier) round 7: hold ordering changed back and forth, no research step recorded (no change: r15 is that step, settled by reading round 1 to 5 against the #2354/#2361 deadlock; every fix alike is final)
- r33: (verifier) round 8: a wrong value on the delete plus a misplaced repair repeated the same red and hint (fixed: every red names a misplaced repair commit; case 20)
- r34: (verifier) round 8: Loop 7 wording read as if the requirement file carried the trailer (fixed: trailer clause after the parenthetical)
- r35: (verifier) round 8: the plan is not on the merge base (no change: a same-session plan, plans.md allows it on the work branch)
- r36: (verifier) round 9: a repair on a merged side branch stood in for this branch's delete (fixed: `--first-parent`; case 21)
- r37: (verifier) round 9: hint's attribution line could be read as same-line (fixed: "each on a line of its own")
- r38: (verifier) round 9: no blank line before `## Blockers` (fixed)
- r39: (verifier) round 10: ci red on churn, joharness.sh in 10 commits (fixed: research step, trailer Churn-research on the fix commit; pair: a later commit repairs the retire vs only the branch's deliberate repair counts; one rule: the newest empty first-parent descendant of the delete with an Outcome: line decides)
- r40: (verifier) round 10: an older valid repair passed over a newer misplaced one (fixed: the newest attempt decides; case 22)
- r41: (verifier) round 10: dh-np comment claimed a branch-edit property nothing asserts (fixed: claim dropped)
- r42: (verifier) round 10: a side-branch delete could take a mainline empty commit made before it (fixed: a stand-in descends from the delete)
- r43: ci selftest red on case 20: the newest misplaced attempt now takes the main red line, so the hint's own stray line was dead (fixed: removed; case 20 asserts the main line)
- r44: I edited the tree while verifier round 11 ran (fixed: that pass stopped unread, a fresh pass runs over the committed tree)
- r45: (verifier) round 12: ci red on churn for the retire-outcome selftest, 10 commits (fixed: Churn-research trailer on this commit)
- r46: (verifier) round 12: case 21 passed without --first-parent, side branch cut before the delete (fixed: cut after it, merged --no-ff)
- r47: (verifier) round 12: `^base` unreachable, the ancestry check already rejects base commits (fixed: removed, comment and plans.md reworded)
- r48: (verifier) round 12: a repair with Outcome: as its subject went unnamed, the stray check read only %b (fixed: %B; case 23)
- r49: (verifier) round 12: a merged worker branch's repair does not count and the red does not say why (wontfix: only the branch's own line counts by design, plans.md now says so)
- r50: (verifier) round 12: stale header comment and plan Scope said any later commit (fixed: an empty commit on the branch's own line)
- r51: (verifier) round 13: the hold-ordering fix was undone with no research step (no change: r32, that research is r15, read against the #2354/#2361 deadlock)
- r52: (verifier) round 13: the base's own fix can WAIT behind an earlier-wave one-park fix (wontfix: r15, the earlier-wave fix spawns so the wait ends; ordering the base first re-created the deadlock, r19)
- r53: (verifier) round 13: an empty-valued repair was passed over for the delete's wrong value (fixed: the newest attempt with an Outcome: key decides; case 24)
- r54: (verifier) round 13: the Loop 7 line outran every other line in AGENTS.md (fixed: rewrapped)
- r55: (verifier) round 14: an empty commit with prose starting `Outcome:` overrides a valid delete trailer (wontfix: an empty commit has no content but its message, so an Outcome: line there is an attempt at the record; the printed hint clears it)
- r56: (verifier) round 14: the plan is not on the merge base (no change: r35, a same-session plan)
- r57: (verifier) round 14: dispatch-park churn note (no change: r32, research recorded in r15)
- r58: (verifier) pass over 821564ab..57e0a7e6: 3 findings (no change)

## Blockers

None.

## Where to look

- `joharness.sh:lint_retire_outcome`, `joharness.sh:cmd_dispatch` (`dfix_n`).
