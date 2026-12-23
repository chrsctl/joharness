---
workstream: orchestrator-reroot-at-cap
status: in-progress
branch: claude/gifted-clarke-7g3f69
pr: none
plan: orchestrator-reroot-at-cap
issue: 867
session: https://claude.ai/code/session_01J1YMK3RBsvtQ7iBDeSGvBF
agent: sonnet
updated: 2026-12-23
next: Verifier re-pass over the fix commit, then ci and verify, retire, pull request
---

## Goal

At the lineage cap an orchestrator keeps running in one session for good. Hand
over through the keeper instead.

## Decisions

- The maintainer replaced #867's option 1 on 2026-12-23, in this session, and
  ordered the build here; recorded on #867 and,
  as ordered, in `docs/adr/`, the shape
  `chrsctl/gx` uses.
- A fallback wake, armed before the retitle, answers option 2's risk (keeper
  spawn refused, fleet stops): nobody has to measure the classifier first, the
  hand-over measures it each time and takes the title back.
- One try per session (`rerooted=`): each failed try costs a pass interval.

## Rejected

- Probing the keeper's spawn beforehand: a probe is itself an orchestrator.

## Review

- r1: (verifier) "a retired title is final" forbade the take-back (fixed)
- r2: (verifier) "created after the first wake" had no read that returns it (fixed: the "ended" branch is gone; a finished queue ends at RUN END)
- r3: (verifier) a successor that dies in its first turn left no orchestrator (fixed: the wake re-arms until the successor holds its own)
- r4: (verifier) `rerooted=` was not run-scoped, so the try could loop (fixed)
- r5: (verifier) the resumed pass lost `killing=`, `seen=` and leads (fixed: the wake is whole, the successor cuts)
- r6: (verifier) a refused fallback arm left no wake (fixed: arms as §4)
- r7: (verifier) the ledger was lost with a dead successor (fixed with r3)
- r8: (verifier) a human's stop in the window could be overridden (fixed: it deletes the wake)
- r9: (verifier) the Retired bullet's next sentence contradicted the pointer (fixed)
- r10: (verifier) the keeper's "start /orchestrator" push precedes the resume (wontfix: right advice inside the window, and the resume's own push corrects it)
- r11: (verifier) docs omitted the "ended" branch (fixed: the branch is gone)
- r12: (verifier) needles missed the refusal rows (fixed)
- r13: (verifier) new docs folder without an index (no change: `map` indexes product folders, its output is read before the pull request)
- r14: (verifier) spawn prompt carried more than allowed (no change: the re-pass prompt is bare)
- r15: (verifier) the resumed pass skipped the `@new` rebuild, so a dead successor's manager could be spawned twice (fixed)
- r16: (verifier) the ADR's recover command printed no plan text (fixed: `-p`)
- r17: (verifier) re-pass prompt named a base that is not the merge base (no change: agent-selection.md sets a re-pass base)

## Blockers

None.

## Where to look

- `.agents/docs/orchestrator-reference.md:## RETIRE` — step 1 is the cap.
