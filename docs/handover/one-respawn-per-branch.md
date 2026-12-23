---
workstream: one-respawn-per-branch
status: in-progress
branch: manager/one-respawn-per-branch
pr: none
plan: one-respawn-per-branch
issue: 942
session: https://claude.ai/code/session_01J1YMK5ZQnfuUamaRVvPLPp
agent: opus
updated: 2026-12-23
next: Retire, open the pull request, finish
---

## Goal

Issue 942: the health pass must never put a second manager onto a branch that
already has a live successor.

## Decisions

- A1: confirmed — `orchestrator.md` §2, "`get_session` on its `session:` URL, else by title".
- A2: confirmed by reading — §1 turns a RESPAWN's `@new` into `@<head>` at once, since the branch is claimed; the URL is the predecessor's until a push. Not run live.
- A3: confirmed — `git show 9d0f6fee`, r24/r33/r37/r41: each fix changed the lookup OR the spawn gate, never both.
- One section, `orchestrator-reference.md` § Stem sessions, owns both: JUDGED (who speaks for the stem: ledger `sid=`, titles, URL, never FOREIGN) and one gate before every spawn. §2 only points at it: the file is at its byte bound.
- A successor inherits the branch's old push age and `LOOP?`: without the STARTING row the new lookup would nudge, then kill it.
- A FOREIGN session cannot be nudged, so IDLE plus age decides DEAD; RUNNING or REQUIRES_ACTION is always LIVE. The CEILING frees the slot, not a live one's stem.

- Research step, the other-repository skip (r21, r31, r35): (1) another repository's manager never holds our stem; (2) a session that may be on our stem is never skipped. (3) an unproven row never reads as ours. One rule per kind of evidence: ledger and git put a session on the stem, a title needs proof both ways, unproven = FOREIGN (held, untouched, reported).

- Research step, unledgered rows (r42, r46, r47): (1) no first spawn beside a manager not yet known; (2) a finished or released manager never holds its item. Resolved: state tells them apart, a finished one reads IDLE; a live one holds its stem, no ledger entry; the gate table is for replacements only.
- Research step, § Resume's FAILED session (r58, r64): (1) archived before its successor; (2) no archive before the guarded record is pushed. Resolved by order: push, archive, RESPAWN.

## Rejected

- ADOPT every pass, and the gate on first spawns: both catch finished managers (r46, r47).
- Title lookup alone: with no `list_sessions` the successor is unseen; hence `sid=`.
- Keeping an unclaimed `@new` beside a live FOREIGN: holds a slot with no exit. Dropping it: loses `respawns=` and the gate. Hence `@held`.

## Review

- r1: (plan-checker) case 3 against the CEILING release (fixed: plan and § Foreign managers)
- r2: (plan-checker) "dead" undefined for a FOREIGN one (fixed: DEAD in § Stem sessions)
- r3: (plan-checker) "never stop either" against stopping ours (fixed: plan says ours may be stopped, nothing spawned)
- r4: (plan-checker) no fallback when a stop is impossible (fixed: § Optional tools)
- r5: (plan-checker) acceptance walk is prose, no failure stated (fixed: failure line added; a rule text has no runnable form)
- r6: (plan-checker) two clauses with no walked case (fixed)
- r7: (plan-checker) § Resume respawns off the same read (fixed)
- r8: (plan-checker) `ci`/consumer items state no failure (no change: any other output is red)
- r10: (verifier) an IDLE unpushed successor is killed on its predecessor's `LOOP?` (fixed)
- r11: (verifier) a failed `list_sessions` leaves the first spawn ungated (fixed)
- r12: (verifier) a truncated list read as complete; a URL-only FOREIGN claimer read as ours (fixed: paged to 7 days, no row = FOREIGN)
- r13: (verifier) dropping the entry resets `respawns=` (fixed: `@held`)
- r14: (verifier) one gate row and three `sid=` edits unpinned (fixed)
- r15: (verifier) "ours gone" is false when ours never existed (fixed)
- r16: (verifier) ours, older than the paging cut, reads FOREIGN (fixed: `get_session` carries `parent_session_id`, read on this session 2026-12-23)
- r17: (verifier) `@held` beside a live one of ours has no exit (fixed: back to `@new`)
- r18: (verifier) "claimed" undefined for a retired edge branch (fixed)
- r19: (verifier) `(sid= too)`, the `@held` slot clause and exits unpinned (fixed)
- r20: (verifier) paging assumes newest first (no change: measured, `list_sessions` 2026-12-23, `created_at` descending)
- r21: that same read lists other repositories' managers, a same-stem one would hold ours (fixed: on no stem here)
- r22: (verifier) the other-repository test misses § Foreign managers and the rebuild (fixed: it lives there now)
- r23: (verifier) §1 never reaches the "claimed" definition (fixed: §1 says edge too)
- r24: (verifier) with no `list_sessions` a FOREIGN claimer reads as ours (fixed)
- r25: (verifier) `@held` back to `@new` can pass the cap by one (fixed)
- r26: (verifier) an aged edge respawn sits outside the cap until its push (no change: § Held by human accepts it, the edge slot rule is dispatch's)
- r27: (verifier) pass over 31c01c18..ae9a3f1e: 6 findings (no change)
- r28: (verifier) pass over ae9a3f1e..661f4ae9: 5 findings (no change)
- r29: (verifier) pass over 661f4ae9..a6fa6c41: 5 findings (no change)
- r33: (verifier) pass over a6fa6c41..d253bf06: 3 findings (no change)
- r30: (verifier) the spawn prompt named a commit (no change: a re-pass needs its range)
- r31: (verifier) a session naming this repository and a second one is skipped (fixed: none naming this one)
- r32: (verifier) no pass lines in this file (fixed: r27 to r29, r33)
- r34: (verifier) pass over d253bf06..e44a2a3b: 2 findings (no change)
- r35: (verifier) an empty `sources` list reads as another repository (fixed: research step in Decisions; skip only on proof)
- r36: (verifier) r33 stood after fixes it does not cover (fixed: moved)
- r37: (verifier) pass over e44a2a3b..7feba939: 3 findings (no change)
- r38: (verifier) the branch's own `session:` URL can be skipped as elsewhere (fixed: evidence 1)
- r39: (verifier) an unproven parentless row reads as ours and hides ours (fixed: evidence 4)
- r40: (verifier) the `sid=` exemption unpinned (fixed: each evidence line has a needle)
- r41: (verifier) pass over 7feba939..db205761: 3 findings (no change)
- r42: (verifier) a row unproven first and proven later is adopted by nobody, its first spawn ungated (fixed: ADOPT, the gate names first spawns)
- r43: (verifier) evidence 4's effect unpinned (fixed)
- r44: (verifier) the foreign report line misstates an unproven row (fixed: a line of its own)
- r45: (verifier) pass over db205761..077f0f8c: 4 findings (no change)
- r46: (verifier) ADOPT re-adopts finished and released managers, ends on `failed=` (fixed: ADOPT removed)
- r47: (verifier) the first-spawn gate never frees a stem with a finished IDLE manager (fixed: gate back to replacements)
- r48: (verifier) ADOPT trips the no-exit alarm (fixed: removed with it)
- r49: (verifier) no needle says what must not be held (fixed)
- r50: (verifier) pass over 077f0f8c..766d1398: 5 findings (no change)
- r51: (verifier) the hold misses a row with a parent (fixed: UNLEDGERED, any row not FOREIGN)
- r52: (verifier) `orchestrator.md` still gates every spawn (fixed: every respawn)
- r53: (verifier) `REQUIRES_ACTION` and old RUNNING rows are not held (fixed: state alone decides)
- r54: (verifier) the hold is silent (fixed: a report line)
- r55: (verifier) a `failed=` stem costs a slot (fixed)
- r56: (verifier) pass over 766d1398..6ba80cae: 5 findings (no change)
- r57: (verifier) a first-spawn-only pass never reads the errored-list stop (fixed: stated at the read, § Foreign managers)
- r58: (verifier) § Resume's and § Relay's FAILED session matches no free row (fixed: archived first)
- r59: (verifier) an unledgered hold reaches no human (fixed: one push)
- r60: (verifier) the hold's slot clause unpinned (fixed)
- r61: (verifier) an IDLE unclaimed unledgered manager is not held (wontfix: a finished one reads the same, r46; the rule now says accepted)
- r62: (verifier) pass over 6ba80cae..04323a2d: 6 findings (no change)
- r63: (verifier) `ci` red on churn, `orchestrated.sh` in 10 commits (fixed: research step in Decisions, its trailer)
- r64: (verifier) a FAILED session is archived before the guarded push (fixed: order spelled)
- r65: (verifier) the unledgered push shares `foreign=` (fixed: its own key)
- r66: (verifier) a limited IDLE session reads alive and FAILED at once (fixed: alive)
- r67: (verifier) the unread-list stop has no override where it is read, and stands twice (fixed: once, there)
- r68: (verifier) the prompt's base is no merge base (no change: a re-pass starts at the last pass)
- r69: (verifier) pass over 04323a2d..7e008c89: 4 findings (no change)
- r70: (verifier) the Churn-research trailers do not parse, a blank line follows them (fixed: contiguous, on this commit, for both files)
- r71: (verifier) `orchestrator-reference.md` is at the ceiling too (fixed: same commit)
- r72: (verifier) § Out-of-band arm drops `unledgered=` (fixed)
- r73: (verifier) the key's once-only half unpinned (fixed)
- r74: (verifier) pass over 7e008c89..3b69720b: 2 findings (no change)
- r75: (verifier) an arm with no wake pending drops `unledgered=` and `foreign=` (wontfix: one repeated notification, never a spawn, the hold is recomputed each turn)
- r76: (verifier) the Churn-research trailers sit after their fix commits (wontfix: the originals do not parse and a pushed branch is not rewritten; no red is hidden, ceiling 10)
- r9: (plan-checker) two more plans share files (no change: paths are `shared:`)

## Blockers

None.

## Where to look

- `.claude/commands/orchestrator.md:RESPAWN` — the rows and the respawn prompt.
