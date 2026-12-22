---
workstream: cover-wake-live-check
status: in-progress
branch: claude/cover-wake-live-check
pr: none
plan: cover-wake-live-check
issue: 918
session: https://claude.ai/code/session_01J1YMK7UThAKcSVjqgAVBpm
agent: sonnet
updated: 2026-12-22
next: Verifier pass, ci, verify, retire and open the pull request (Closes #918, Refs #944)
---

## Goal

Record what a real self-swapped orchestrator did with the cover wake (issue
873, issue 918). No file changes beyond the queue's own.

## Decisions

- A1: confirmed — `list_triggers` (`recurring` false, `include_completed` true, pages 1 and 2 of more): three fired `cover=yes` wakes for chrsctl/joharness, one pending.
- A2: confirmed — `list_events` on session_01J1YMK3irG1hMri9ukjJr2E back to its first event: the original prompt's turn was cut at 07:33, resumed 18:56, made `send_later` `cover=yes` at 18:57:16, first `result` at 18:57:47.
- (a) judged by turn order on all three, from `list_events` (kinds `user`, `assistant`, `result`): `send_later` `cover=yes` before the first `result`. 3irG = session_01J1YMK3irG1hMri9ukjJr2E, 18:57:16 (result 18:57:47); 7DZV = session_01J1YMK7DZVqso2eK4eY7gYv, 19:53:32 (result 19:54:01); 4s1v = session_01J1YMK4s1vqKHZu5emcsYFP, 20:50:26 (result 20:51:01).
- (b) read on all three, fired at 19:58:33, 20:54:18, 21:51:29: `ReadNotifications`, `get_session` (title retired), a report opening `retired: 💤 orchestrator (retired): chrsctl/joharness`; no dispatch, spawn or wake. Retired runs before Cover, so no `defect:`; the skipped `git fetch` ahead of it is r3.

## Rejected

## Review

- r1: Cover past Retired did not run in any of the three fired wakes found (wontfix: forcing a sample is out of scope; leftover #944)
- r2: first sample armed the wake after dispatch reads, later than COVER WAKE's ordering (wontfix: rule edits out of scope; leftover #944)
- r3: (verifier) the three wake turns skipped the `git fetch origin main` Pass entry puts ahead of Retired (wontfix: rule and session behaviour out of scope; leftover #944)
- r4: (verifier) (b) said one report line and no other call; turns also called `ReadNotifications` (fixed)
- r5: (verifier) (a) was judged on one session only though all three were read (fixed)
- r6: (verifier) #944 r1 claimed more than the two pages read and cited `get_trigger`, two of the first pass's findings (fixed)
- r7: (verifier) the spawn prompt carried a focus beyond `.agents/docs/subagents.md` (no change)
- r8: (verifier) pass over ab5f6c99..7876c041: 6 findings (no change)
- r9: (verifier) pass over 7876c041..5a5938b1: 1 findings (no change)
- r10: (verifier) two of three sample sessions named by short tags only, no call named (fixed)
- r11: (verifier) first pass line counted 6 findings against 5 tagged lines; r6 holds two (fixed)
- r12: (verifier) (b) did not record what each report said (fixed)
- r13: (verifier) pass over 5a5938b1..5b0e0f12: 2 findings (no change)
- r14: (verifier) r9 and r13 pass lines were committed beside the findings they count (no change: the next pass line follows in its own commit)
- r15: (verifier) pass over 5b0e0f12..fee6803b: 1 findings (no change)

## Blockers

None.

## Where to look

- `docs/plans/cover-wake-live-check.md` — steps and acceptance.
