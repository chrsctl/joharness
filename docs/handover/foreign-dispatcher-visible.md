---
workstream: foreign-dispatcher-visible
status: in-progress
branch: foreign-dispatcher-visible
pr: none
plan: foreign-dispatcher-visible
issue: none
session: https://claude.ai/code/session_01J1YMK4u8fvmHwM9yccr1ai
agent: opus
updated: 2026-12-03
next: rerun ci and selftest, verifier round 3, then finish
---

## Goal

Make the orchestrator see managers it did not spawn (FOREIGN: adopt, report
parent once) and give a human control session a sanctioned way to order spawns
through the orchestrator, sender confirmed from the control plane. Report #798, F8.

## Decisions

- A1: confirmed — `.agents/docs/orchestrated.md:90` "a `RUNNING` session titled `🎼 orchestrator: <repo>`".
- A2: confirmed in part — the Claude Code Remote `list_sessions` tool description says rows carry `parent_session_id` "where shown"; no output in the report. The control-session check fails closed when the read shows the field on no row.
- A3: refuted in part — § Relay already takes GitHub answers; it refuses only the peer `send_message`. Plan fixed: the peer message is the second route.
- Sender identity comes from the delivery's sender id plus `list_sessions`/title/parent reads, never from the message body (plan Trap).
- FOREIGN = parent names no orchestrator-titled session, so a predecessor's spawns after a SWAP are not foreign (the Start rebuild already adopts those).
- Rules go to the reference; orchestrator.md carries pointers only (57 bytes of budget left; bound not raised).
- The count runs after dispatch, never before: dispatch already counts a claimed manager; an unclaimed one costs the turn one spawn and its stem, and is never ledgered (§ Unclaimed spawn rows would archive it). Deviates from the base plan's "adopt into the ledger": a ledger entry is what archived it.
- Built by the manager directly, no worker: the selftest pins sentences the doc edits write, so every file is sequential on one text.

## Rejected

## Review

- r1: (plan-checker) orchestrator.md has 57 bytes of budget left; scope did not say where the rule fits (fixed: rule in the reference, pointers only, existing text tightened)
- r2: (plan-checker) A3 false: § Relay already accepts GitHub answers (fixed: A3 restated, refuted in part)
- r3: (plan-checker) answering a block already has a GitHub path (fixed: the peer message named the second route)
- r4: (plan-checker) adoption has no ledger token and no once-key (fixed: `<stem>@new respawns=<RESPAWN_LIMIT>`, `foreign=<parent>` once-key)
- r5: (plan-checker) the health pass cannot see foreign sessions; foreign vs predecessor ambiguous (fixed: one `list_sessions` read per pass at §1; parent names no orchestrator-titled session)
- r6: (plan-checker) no field names the sender; the "never a peer's send_message" clause would contradict (fixed: delivery sender id + list_sessions/title/parent check, the clause gains its exception)
- r7: (plan-checker) A2 evidence misattributed (fixed: tool description cited, confidence medium, check fails closed)
- r8: (plan-checker) acceptance lacks commands and failure shapes (fixed: verify count, grep hits, revert-fails line)
- r9: (plan-checker) consumer acceptance not runnable here (fixed: marked not runnable here; stays as a post-sync check)
- r10: (plan-checker) anchor `orchestrator.md:## The loop` wrong (fixed: `## 1. Read`, `## 2. Health pass`)
- r11: (plan-checker) acceptance misses Relay and control-session text; #2023 and A1 unaddressed (fixed: grep acceptance added; #2023 and the title check named out of scope)
- r12: (plan-checker) overlap with other queued plans on shared paths (no change: all `shared:`, reconcile merge expected)
- r13: (plan-checker) round 2: "Never: carve…" readable as a ban, contradicting § Relay's exception (fixed: Never bullet gains the exception, spelled as an edit)
- r14: (plan-checker) round 2: §2's "list_sessions … once per session" left standing (fixed: amended to once per pass, §1's, before dispatch)
- r15: (plan-checker) round 2: keeper-silent-report competes for the same 57 bytes (fixed: this plan nets zero or fewer bytes on orchestrator.md, a `wc -c` acceptance)
- r16: (plan-checker) round 2: "live" manager undefined (fixed: not `ARCHIVED` or `COMPLETED`, the Start rebuild's words)
- r17: (plan-checker) round 2: FOREIGN gaps: no field, parent gone, repo of the title, item-file filter (fixed: each named)
- r18: (plan-checker) round 2: `git stash` revert check is a no-op after commit (fixed: merge-base checkout of the three docs, FAIL count)
- r19: (plan-checker) round 2: spelling-case acceptance has no command or needles (fixed: needles and command named)
- r20: (plan-checker) round 2: consumer acceptance not runnable here (no change: `ci` requires it for a shipping change)
- r21: (plan-checker) round 2: acceptance lacks failure shapes (fixed: merge-base baselines given)
- r22: (verifier) a claimed foreign manager was rebuilt as `@new` every pass, counted twice in slots and holding the scout (fixed: adoption runs right after dispatch; a stem dispatch lists in flight is not adopted; an unclaimed adoption costs this turn one spawn, then counts as pending)
- r23: (verifier) a hand-started session's agent could relay a delegation the human never typed (fixed: delegation excluded, each order acted on is pushed to the human; residual stated in orchestrated.md)
- r24: (verifier) an out-of-band order turn had no dispatch or adoption to check the spawn against (fixed: that turn runs dispatch and § Foreign managers first)
- r25: (verifier) "list_sessions once per pass" contradicts § Relay's read this turn (fixed: "§1's and § Relay's")
- r26: (verifier) stale `## The loop` anchor in this file (fixed)
- r27: (verifier) two orchestrator.md sentences removed only to pay bytes (no change: both duplicated elsewhere, the revised plan allows it)
- r28: (verifier) check (i), the delivery's sender id, unverifiable in this checkout (wontfix: platform format, outside the repo; the check fails closed and the PR body names it)
- r29: (verifier) round 2: excluding delegation protects nothing, an agent can phrase its decision as an answer (fixed: a control session's answer is relayed as the control session's, `Answered from control session <id> (<title>):`, never as the human's words)
- r30: (verifier) round 2: an adopted `@new` foreign manager meets § Unclaimed spawn rows and is archived (fixed: counted each turn, never ledgered)
- r31: (verifier) round 2: the human spawning second onto an item goes unreported; once-per-parent hides it (fixed: once per stem, `two managers on <stem>` line)
- r32: (verifier) round 2: an order forwarded by a retired orchestrator fails check (iii) silently (fixed: reported, human told to message the live one)
- r33: (verifier) round 2: out-of-band arm drops `foreign=` keys (fixed: carried into the new wake)
- r34: (verifier) round 2: any of the human's sessions in any repo passes (fixed: check (v), `session_context.sources` names this repository)
- r35: (verifier) round 2: plan's acceptance runs `verify`, which never runs the selftest (fixed: `.agents/harness/selftest.sh`; measured 18 failures on the merge base)
- r36: (verifier) round 2: FOREIGN is "no orchestrator of this repo", not "not this orchestrator" (no change: a second live orchestrator is § Duplicate's matter)

## Blockers

None.

## Where to look

- `.claude/commands/orchestrator.md:## 1. Read` — the pointer to § Foreign managers, right after dispatch.
- `.agents/docs/orchestrator-reference.md:Relay` — who may relay.
