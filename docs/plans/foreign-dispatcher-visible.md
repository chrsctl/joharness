---
plan: foreign-dispatcher-visible
urgency: normal
agent: opus
effort: high
needs: none
requirement: none
serves: all
issue: none
scope: shared:.claude/commands/orchestrator.md, shared:.agents/docs/orchestrated.md, shared:.agents/docs/orchestrator-reference.md, shared:.agents/harness/selftest/orchestrated.sh
---

## Goal

A human-started session that spawns and archives managers acts as a second orchestrator, and the harness cannot see it. In chrsctl/gx (2026-12-02/03) the session "Open work and PRs review" spawned 6 managers, archived one, closed 5 issues and raised a knob; two managers held #2354 at once; the orchestrator's ledger kept #2023 closed after the human reopened it. The "two orchestrators" check keys on the title `🎼 orchestrator: <repo>`, which that session did not carry. And § Relay accepts only text typed in the orchestrator's own turn, which pushed the human around it. Make the orchestrator see managers it did not spawn and give a human session a sanctioned way to order spawns through it. Report: #798, F8. Full report: `git show 1162adc8:docs/research/manager-wall-time-off-the-diff.md`.

## Scope

- `.claude/commands/orchestrator.md` — health pass: a `🔨 manager:` session whose `parent_session_id` is not this orchestrator is FOREIGN: adopt it into the ledger (never kill it on that ground), and report its parent to the human once.
- `.agents/docs/orchestrated.md` — the human control session: what it may do (order a spawn, answer a block) and how the orchestrator learns of it (a peer message carrying the order is a relay the orchestrator acts on, once confirmed against the control plane).
- `.agents/docs/orchestrator-reference.md` § Relay — accept that peer message, with the check that names who sent it.
- `.agents/harness/selftest/orchestrated.sh` — spelling cases.

## Assumptions

- A1: the two-orchestrator check keys on the title — evidence: `.agents/docs/orchestrated.md` (`Two orchestrators are the collision to avoid`) — confidence: high
- A2: `list_sessions` rows carry `parent_session_id` — evidence: control-plane output quoted in the report's Method — confidence: high
- A3: § Relay accepts only text in the orchestrator's own turn — evidence: `.agents/docs/orchestrator-reference.md` (`Relay`) — confidence: medium; the manager quotes the sentence

## Out of scope

- Forbidding human sessions from spawning. The human may; the plan makes it visible.
- Any `joharness.sh` change.

## Acceptance

- A new spelling case in `.agents/harness/selftest/orchestrated.sh` pins the added sentence, and fails on the merge base (name it in the PR body).
- `./joharness.sh ci` — `ci: pass`.
- `grep -n "FOREIGN" .claude/commands/orchestrator.md` — at least one hit.
- Consumer side: after the next harness sync into a consumer, that consumer's `./joharness.sh ci` prints `ci: pass`.

## Where to look

- `.agents/docs/orchestrated.md:Two orchestrators are the collision to avoid` — the title-keyed check.
- `.agents/docs/orchestrator-reference.md:Relay` — who may relay.
- `.claude/commands/orchestrator.md:## The loop` — the health pass.

## Traps

- Don't decide who may approve by reading what they wrote: confirm a relayed order's sender from the control plane, never from the message text.
