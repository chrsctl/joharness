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
next: Verifier pass, ./joharness.sh verify, then finish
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

## Rejected

- Title lookup alone: with no `list_sessions` the successor is unseen; hence `sid=`.
- Keeping an unclaimed `@new` beside a live FOREIGN: holds a slot with no exit; the entry is dropped.

## Review

- r1: (plan-checker) case 3 against the CEILING release (fixed: plan and § Foreign managers)
- r2: (plan-checker) "dead" undefined for a FOREIGN one (fixed: DEAD in § Stem sessions)
- r3: (plan-checker) "never stop either" against stopping ours (fixed: plan says ours may be stopped, nothing spawned)
- r4: (plan-checker) no fallback when a stop is impossible (fixed: § Optional tools)
- r5: (plan-checker) acceptance walk is prose, no failure stated (fixed: failure line added; a rule text has no runnable form)
- r6: (plan-checker) two clauses with no walked case (fixed)
- r7: (plan-checker) § Resume respawns off the same read (fixed)
- r8: (plan-checker) `ci`/consumer items state no failure (no change: any other output is red)
- r9: (plan-checker) two more plans share files (no change: paths are `shared:`)

## Blockers

None.

## Where to look

- `.claude/commands/orchestrator.md:RESPAWN` — the rows and the respawn prompt.
