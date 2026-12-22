---
workstream: answered-block-wakes
status: in-progress
branch: claude/answered-block-wakes
pr: none
plan: answered-block-wakes
issue: 896
session: https://claude.ai/code/session_01J1YMK6jvLbnCNpuzsSu5HG
agent: opus
updated: 2026-12-22
next: Retire the plan and this file, open the PR, finish, merge
---

## Goal

Answered or stuck items never resume (issue 896): an "after those plans"
answer stays on the blocked branch, reports go to a retired orchestrator, a
session waits on a permission prompt nobody sees.

## Decisions

- A1: confirmed — `joharness.sh:release_edge` reads stems off the queue's
  `blocked by:` label only and needs `ets > block ts`.
- A2: confirmed — `get_session` on a gx manager refused a force-push on
  2026-12-18, read 2026-12-22: `session_status` REQUIRES_ACTION, bucket
  BLOCKED, `status_detail` "Waiting on permission: Bash". The status names
  the tool only; the command is in `list_events`, kind `control_request`.
  The bucket alone also reads BLOCKED for an IDLE session asking a question,
  so the row keys on REQUIRES_ACTION.
- An edge the base already carries can never be newer than a new block, so
  that case ends `abandoned` (the queue holds the plan), not `blocked`.
- A retired edge prints `queue held it by`, a live one keeps `queue holds
  it by`: field positions stay, so the readers change by one word.

## Rejected

None yet.

## Review

- r1: (plan-checker) orchestrator.md byte count stale, 1 byte free (fixed: plan Traps)
- r2: (plan-checker) re-block silent on question, label and rests: (fixed: it asks nothing, rests: none)
- r3: (plan-checker) base already carries the edge: stuck for good (fixed: abandoned, the queue holds it)
- r4: (plan-checker) § Lead contradicts the new lead address (fixed: added to Scope)
- r5: (plan-checker) prompted= has no self-swap rule (fixed: § RETIRE keeps it)
- r6: (plan-checker) RELEASE: text and definition go stale for a retired stem (fixed: held wording, orchestrated.md row)
- r7: (plan-checker) "its plan has since retired" reads two ways (fixed: the named item, plan or requirement)
- r8: (plan-checker) acceptance items with no command (fixed: ci against the merge base; consumer check stays after the merge)
- r9: (plan-checker) no acceptance for the release_edge case (fixed: same item names dispatch-park.sh)
- r10: (plan-checker) no item states a failing value (fixed: the red run on the merge base is one)
- r11: (plan-checker) A2 refuted would leave a body-only record (no change: A2 confirmed)
- r12: (plan-checker) seven plans on the same files unnamed (fixed: Traps)
- r13: (plan-checker) Traps names a retired plan (fixed: dropped)
- r14: (plan-checker) no field named for the pending command (fixed: list_events control_request)
- r15: (plan-checker) send_message session_name unverified (no change: the tool's schema says it returns the matches and sends nothing)
- r16: (verifier) shellcheck SC2020 on tr reds ci (fixed: two tr calls)
- r17: (verifier) block pushed, edge not merged: a pass relays or notifies again (fixed: the pull request is readied first, block and merge minutes apart; the gap and its recovery are written down)
- r18: (verifier) an item retired just before the block stays the human's (fixed: item_retired asks no time, ret-e turned round)
- r19: (verifier) lead line lost its transport condition (fixed)
- r20: (verifier) an unclaimed manager on a prompt is still killed (fixed: the rule says CLAIMED, the unclaimed rows own the rest; selftest label narrowed)
- r21: (verifier) release subject, output, report and usage text stale for a retired edge (fixed)
- r22: (verifier) next: stale (fixed)
- r23: (verifier) re-pass: death in the gap wakes nobody when the answer was typed, not on GitHub (fixed: the text says so, the human is notified once)
- r24: (verifier) re-pass: no outcome for a behind branch at step 3, a successor opens a second pull request (fixed: both said)
- r25: (verifier) re-pass: release output shape stale in orchestrated.md (fixed)

## Blockers

None.

## Where to look

- `joharness.sh:release_edge` — the edge that releases a block.
