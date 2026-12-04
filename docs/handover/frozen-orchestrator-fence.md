---
workstream: frozen-orchestrator-fence
status: in-progress
branch: claude/frozen-orchestrator-fence
pr: none
plan: frozen-orchestrator-fence
issue: none
session: https://claude.ai/code/session_01J1YMK7AVxQFyRRQWLakXX4
agent: opus
updated: 2026-12-04
next: Run ci and verify, then finish and merge
---

## Goal

Define a FROZEN orchestrator (RUNNING, no event past JOHARNESS_STALL_MINUTES,
no pending pass wake) so a successor fences it instead of exiting.

## Decisions

- A1: confirmed — reference `## 0. Start` step 3 exits on any older LIVE (RUNNING) orchestrator, no freshness test.
- A2: confirmed — keeper.md SWAP step 1 and orchestrator.md Retired: a retired title is never LIVE, its wake does nothing.
- A3: confirmed — orchestrator session_01J1YMK4qYNH4ii4yE9jt9ro, `list_events` 14:10-14:34 UTC 2026-12-04: largest in-pass gap 0.1 min, inter-pass gaps 10.7 and 11.1 min (IDLE, wake pending); `list_sessions` documents `updated_at` as the last event.
- A4: confirmed by the `interrupt_session` tool description (stops the current turn at the next checkpoint); not exercised live.
- Built by the manager directly, no worker: one definition spelled across four files; a split would hand each worker the whole context anyway.

## Rejected

- None yet.

## Review

- r1: (plan-checker) fence refusal rule collides with § Optional tools rows (fixed: plan says the fence's refusal rule overrides those rows)
- r2: (plan-checker) keeper "candidate" can never be FROZEN; edit the "Each counts when" clause, keep pinned sentence (fixed)
- r3: (plan-checker) needles not expressible with grep -F across lines; step-3-only not expressible (fixed: folded-text needles named)
- r4: (plan-checker) acceptance item 2 passes on a reworded bullet (fixed: added the bullet-kept count)
- r5: (plan-checker) LIVE-by-title undefined, several FROZEN unspecified (fixed: defined, fence each oldest first)
- r6: (plan-checker) orchestrator.md edit ambiguous (fixed: none)
- r7: (plan-checker) traps cite merged plans (fixed: generic shared-file trap)
- r8: (plan-checker) orchestrated.md keeper paragraph and keeper.md human-start paragraph go stale (fixed: both in scope, pins kept)
- r9: (plan-checker) A3/A4 unverified by reader (no change: manager confirmed, see Decisions)
- r10: (plan-checker) round 2: which older sessions get fenced, and where in step 3 (fixed: fence replaces the earlier-created_at check; any non-FROZEN older LIVE = today's exit)
- r11: (plan-checker) round 2: "exit as today's branch" two readings (fixed: run that branch whole, duplicate retitle included)
- r12: (plan-checker) round 2: acceptance items lack failure shape; SHIPS item not runnable here (wontfix: SHIPS is checked by sync after merge; the rest are counts that read red before the build)
- r13: (plan-checker) round 2: git grep -c prints path:N (fixed)
- r14: (plan-checker) round 2: A3 cites wrong row for 23k tokens (fixed)
- r15: (plan-checker) round 2: A3/A4 and the Gas City claim unverified by reader (no change: A3/A4 in Decisions; Gas City claim carries nothing)
- r16: (verifier) JOHARNESS_STALL_MINUTES=0 or small fences a working pass, which holds no wake mid-pass; the knob means manager push cadence (fixed: FROZEN window is the larger of the knob and 45 minutes, needle pinned)
- r17: (verifier) FROZEN is a one-read verdict, no second look (wontfix: the 45-minute floor exceeds any one foreground tool call, capped at 10 minutes, and any plausible clock skew; a second look needs a wait no start turn can hold, and a refused fence exits as today)
- r18: (verifier) orchestrated.md keeper-paragraph FROZEN exclusion unpinned (fixed: needle added)
- r19: (verifier) fence names only list_sessions, not the wake read (fixed: definition names list_triggers, needle pinned)

## Blockers

None. Out of scope: first `./joharness.sh ci` run red on `c2-run: another case's flip is a flip` (FLIP 2), second green; also red on the plan-checker's pre-edit run. Filed #843.

## Where to look

- `docs/plans/frozen-orchestrator-fence.md` — the plan.
