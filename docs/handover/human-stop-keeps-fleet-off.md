---
workstream: human-stop-keeps-fleet-off
status: in-progress
branch: claude/human-stop-keeps-fleet-off
pr: none
plan: human-stop-keeps-fleet-off
issue: 897
session: https://claude.ai/code/session_01J1YMK79mnhZEb5f94fH7F6
agent: opus
updated: 2026-12-23
next: Record the verifier re-pass, retire, open the pull request, finish, merge
---

## Goal

A human's bare Stop of the orchestrator keeps the fleet off until the human
resumes it; every other way an orchestrator ends recovers as today (issue 897,
option 2).

## Decisions

- Hook entry: pull request #988 (`human/human-stop-keeps-fleet-off`, `human-review`), opened 2026-12-23; a human merges it.
- A1: not observable here (no session can press Stop); in the human pull request.
- A2: confirmed — `claude --version` here printed 2.1.357.
- A3: confirmed — `.agents/scripts/sync-to-consumer.sh` syncs `hooks`.
- A4: refuted for the handover hook only, which listed the branch and counted it
  as recent (`orchestrated.sh` case `read no work off it`, 2026-12-23); the hook
  now skips it.
- A5: half confirmed — a session's shell carries `cse_…`; the hook's own
  environment not observed.
- A6: not observed; the fence holds first, so either answer is safe.
- A7: confirmed — `list_sessions` on 2026-12-23: rows with `origin: ios` (a
  human started them) carry no `parent_session_id`, every session a session
  made carries one.

## Rejected

- None yet.

## Review

- r1: (plan-checker) a stopped session with a retired title both holds and never holds (fixed: the record's name wins, it retitles itself live)
- r2: (plan-checker) a retried `hold` could land over a Stop (fixed: `hold` refuses with exit 3, `hold --resume` is the human's)
- r3: (plan-checker) `fleet state` names no holder, so release/hold rules could not be run (fixed: ownership checked inside the command)
- r4: (plan-checker) the id in `notified` and the time in `stopped` undefined (fixed)
- r5: (plan-checker) a failed hold defined for the typed resume only (fixed)
- r6: (plan-checker) a typed question in a stopped session would arm a wake (fixed)
- r7: (plan-checker) Acceptance named no command or failure (fixed)
- r8: (plan-checker) negative cases could pass for the wrong reason, no race case (fixed)
- r9: (plan-checker) `source: user` also covers an interrupt with no named sender (wontfix: A8, the notification names the way back)
- r10: (plan-checker) no `## Issue remainder` for the human parts (fixed)
- r11: (plan-checker) two in-flight plans share files, unnamed (fixed)
- r12: (plan-checker) `stop-and-limit-recovery` described as unmerged (fixed)
- r13: (plan-checker) round 2: four existing texts forbid a retired session to resume (fixed: each named)
- r14: (plan-checker) a control session's message, and an orchestrator it starts, had two readings (fixed: neither resumes)
- r15: (plan-checker) a Stop at a permission prompt leaves no record, unsaid (fixed: Out of scope)
- r16: (plan-checker) a fired cover wake in a parentless session could lift a Stop (fixed: a human's start = no parent and no wake)
- r17: (plan-checker) no session id undefined (fixed)
- r18: (plan-checker) absence checks cannot fail on the base; A4's guard narrower than A4; no failure forms; a stale sentence in orchestrated.md unnamed (fixed)
- r19: (verifier) RUN END's release broke a pinned phrase, ci red (fixed)
- r20: (verifier) a test heredoc's `unset` read as a topic's own, ci red (fixed)
- r21: (verifier) a refused fence, or two orchestrators, leaves the hold with the last taker until the other's next pass (fixed: the exit releases, orchestrated.md states the gap; closing it needs a hold for another session, which would undo the fence)
- r22: (verifier) the docs state the hook as live while its entry waits on a human (fixed: orchestrated.md says so)
- r23: (verifier) orchestrator.md's bound was no count and the comment read as one (fixed)
- r24: (verifier) an unrelated Tools rule was trimmed away (fixed: restored)
- r25: (verifier) two exit-1 checks passed on the base, one race step asserted nothing (fixed)
- r26: (verifier) Pass entry's order sentence lacked Hold (fixed)
- r27: (verifier) re-pass on a detached worktree of the fix commit, base = its parent; reported as not the merge base (no change: the re-pass covers fix commits)
- r28: (verifier) orchestrator.md's bound was not the least that admits the file (fixed)
- r29: (verifier) the duplicate exits' release had no needle (fixed)
- r30: (verifier) two rc-1 checks alone pass on the base (wontfix: the message check beside each fails there)
- r31: (verifier) the plan did not name the exit-1 exception of r30 (fixed: plan text)
- r32: (verifier) pass over 26a0e746..d7e432a5: 4 findings (no change)
- r33: (verifier) pass over fce843fb..e021586b: 1 finding, plan text only (no change)

## Blockers

None.

## Where to look

- `docs/plans/human-stop-keeps-fleet-off.md` — the plan.
