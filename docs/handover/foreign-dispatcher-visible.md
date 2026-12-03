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
next: Plan-checker round 2 on the fixed plan, then write the reference sections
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

## Blockers

None.

## Where to look

- `.claude/commands/orchestrator.md:## The loop` — health pass.
- `.agents/docs/orchestrator-reference.md:Relay` — who may relay.
