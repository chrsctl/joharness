---
workstream: churn-research-exit
status: in-progress
branch: churn-research-exit
pr: none
plan: churn-research-exit
issue: none
session: https://claude.ai/code/session_01J1YMK7UadQwnXzhQWqhkdE
agent: opus
updated: 2026-12-03
next: Confirm A1/A2, spawn plan-checker, pick the record mechanism
---

## Goal

The churn gate's count only rises, so the research step agent-selection.md
prescribes cannot turn it green. Give it an exit the prescribed path reaches.

## Decisions

- A1: confirmed — `churn_top` ran `git log --no-merges --no-renames` over `base..rev`, awk skipped `^docs/(handover|plans|product)/`.
- A2: confirmed — `grep -n research joharness.sh` near `ci_churn` hits only the message lines 644 and 650.
- Mechanism: a commit trailer `Churn-research: <path>: <req> vs <req>`. A `## Review` line lives in the workstream file, which the retire commit deletes, so `finish` and the PR head's `ci` would be red again; a trailer stays in history and `dispatch`/`analysis` (which read `origin/<branch>`, no doc) see it too.
- In `churn_top`, not `ci_churn`: `ci`, `analysis` and `dispatch`'s `LOOP?` agree on one count.
- The record commit counts (restart includes it): the trailer usually rides the fix-once commit.
- Pair compared trimmed, either order; same pair again or no pair restarts nothing (plan Out of scope).
- Session say-so: the trailer is the session's, but `ci` prints the record sha and the pair is in `git log` for the verifier; no record a third party writes exists in `finish`'s reach.

## Rejected

## Review

- r1: (plan-checker) Scope offered a `## Review` line and a trailer as equals; the line is deleted at retire (fixed: plan names the trailer)
- r2: (plan-checker) other `churn_top` callers (analysis, dispatch LOOP?) not decided (fixed: plan changes `churn_top`, all agree)
- r3: (plan-checker) Acceptance gave no failure form (fixed: red forms named)
- r4: (plan-checker) consumer-side Acceptance line not runnable before merge (wontfix: a post-sync observation, same line in every queued plan)
- r5: (plan-checker) swap-in procedure ambiguous (fixed: detached worktree, whole suite, `FAIL:` lines)
- r6: (plan-checker) same-pair rule under Out of scope but needs a parsed pair (fixed: Scope builds it, selftest cases)
- r7: (plan-checker) trailer is still the session's say-so (no change: `ci` prints the record, pair readable in git log; Decisions)
- r8: (plan-checker) four other queued plans scope `shared:joharness.sh` (no change: `shared:` expects a reconcile merge)
- r9: (plan-checker) A2 evidence unquoted (fixed: Decisions quotes it)

## Blockers

None.

## Where to look

- `joharness.sh:churn_top` — the count.
- `joharness.sh:ci_churn` — the verdict.
