---
plan: orchestrator-successor-live
urgency: normal
agent: opus
effort: high
needs: orchestrator-md-headroom
requirement: none
serves: all
issue: 873
scope: .claude/commands/keeper.md, .agents/docs/orchestrator-reference.md
---

## Goal

A self-swap successor holds no `/orchestrator pass` wake in its first turn and its predecessor is retitled 💤, so a keeper wake in that window reads NOT LIVE: a wasted duplicate spawn, or (after #870, in a consumer where `create_session` is refused) a false page. Make the keeper count the successor as LIVE.

## Scope

- `.claude/commands/keeper.md` step 2 — also LIVE: a session titled exactly `🎼 orchestrator: <owner/repo>`, `RUNNING` or `PENDING`, whose `parent_session_id` is a session titled `💤 orchestrator (retired): <owner/repo>`; found with `list_sessions`. Add `list_sessions` to the keeper's tools (`## Tools`) with a fallback: no `list_sessions` or an error = report `keeper: no list_sessions`, skip this clause only.
- `.agents/docs/orchestrator-reference.md` § RETIRE — one line saying the keeper finds the successor by that parent link; no doorbell text is relied on.

## Assumptions

- A1: step 2 today counts only wake-holding sessions, the last reported id and the guard's `parent_session_id` — evidence: `.claude/commands/keeper.md:45-66` — confidence: high
- A2: `list_sessions` is not in the keeper's tool list — evidence: `grep -n list_sessions .claude/commands/keeper.md` (no hit) — confidence: high
- A3: the 💤 retired title is the glossary spelling — evidence: `.agents/docs/glossary.md` — confidence: medium; builder verifies

## Out of scope

- A doorbell carrying the successor id (doorbell text is never read: design change).
- `.claude/settings.json` and other core paths: if the tool list needs a permission there, stop and file a `human/` plan, never edit it.
- #870's notify-instead-of-refused-spawn work (separate issue).

## Acceptance

- `grep -n list_sessions .claude/commands/keeper.md` — step 2 and `## Tools` both name it.
- `./joharness.sh selftest` — 0 failed (reading budgets included).
- `./joharness.sh ci` and `./joharness.sh verify` — green.

## Escape

- Entry: keeper wake lands inside a successor's first turn.
- Gate: step 2's added LIVE clause.
- Route: keeper step 2, then step 3 only when no clause matches.

## Where to look

- `.claude/commands/keeper.md` steps 2–3.
- `.agents/docs/orchestrator-reference.md` § RETIRE.

## Traps

- Plan `orchestrator-md-headroom` also edits `orchestrator-reference.md`: merge `origin/main` before editing it.
- Reasoned, not measured: how often the window is hit is unknown; do not add a retry or a delay.
- A session with tag `config:no-git-repo` is never LIVE (step 2 rule stays).
