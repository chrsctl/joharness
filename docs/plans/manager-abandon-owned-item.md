---
plan: manager-abandon-owned-item
urgency: normal
agent: sonnet
effort: medium
needs: none
requirement: none
serves: all
issue: none
scope: shared:.claude/commands/manager.md, shared:.agents/docs/manager-reference.md, shared:.agents/harness/selftest/orchestrated.sh
---

## Goal

A manager that finds its item already owned by another branch stands down but leaves its claim, and a human has to release it. In chrsctl/gx on 2026-12-02 the second manager on #2354 stood down at 12:13Z; its branch `claude/deliver-oracle-clock` waited until a human ran `./joharness.sh release --human` at 18:02Z after a plain `release` refused (claim neither stale nor done). Before exit, such a manager writes `status: abandoned` with the owning branch in `next:`, and pushes. Report: #798, F13. Full report: `git show 1162adc8:docs/research/manager-wall-time-off-the-diff.md`.

## Scope

- `.claude/commands/manager.md` §1 Claim — one sentence: overlap found after claiming (`/who`, or the item's plan or fix already on another branch) = write `status: abandoned`, `next:` naming the owning branch, push, exit.
- `.agents/docs/manager-reference.md` — the same under the section on claims, with what `release` then reads.
- `.agents/harness/selftest/orchestrated.sh` — the spelling case.

## Assumptions

- A1: `release` refuses a claim that is neither stale nor done — evidence: `joharness.sh:cmd_release` — confidence: high
- A2: `status: abandoned` is a status the harness reads as released — evidence: `grep -n "abandoned" joharness.sh .agents/docs/handover.md` (the manager quotes it; refuted = add the plan's own `## Decisions` line and pick the status that is) — confidence: medium

## Out of scope

- Changing `cmd_release`.

## Acceptance

- A new spelling case in `.agents/harness/selftest/orchestrated.sh` pins the added sentence, and fails on the merge base (name it in the PR body).
- `./joharness.sh ci` — `ci: pass`.
- `grep -n "abandoned" .claude/commands/manager.md` — a hit in §1.
- Consumer side: after the next harness sync into a consumer, that consumer's `./joharness.sh ci` prints `ci: pass`.

## Where to look

- `.claude/commands/manager.md:## 1. Claim` — where the rule goes.
- `joharness.sh:cmd_release` — what the human had to run.

## Traps

- One item per session: the manager exits; it does not adopt the other branch's work.
