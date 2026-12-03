---
plan: churn-research-exit
urgency: normal
agent: opus
effort: high
needs: none
requirement: none
serves: all
issue: none
scope: shared:joharness.sh, .agents/harness/selftest/ci-churn.sh, .agents/docs/agent-selection.md
---

## Goal

The churn gate counts commits touching one file over `merge-base..HEAD`, so its number only rises. `agent-selection.md` § Review churn tells the session to stop patching, do a research step, then fix once; doing exactly that adds commits, and the gate stays red until `JOHARNESS_CHURN_LIMIT=0`, the override meant for genuine large rework. In chrsctl/gx (web-main-server-deployed, 2026-12-03) `churn browser_half.py rewritten in 12 commits (ceiling 10)`, then 13, and the manager concluded `finish` needs the override. Give the gate an exit the prescribed path reaches. Report: #798, F5. Full report: `git show 1162adc8:docs/research/manager-wall-time-off-the-diff.md`.

## Scope

- `joharness.sh` — `churn_top` (so `ci_churn`, `analysis` and `dispatch`'s `LOOP?` agree): count a file from the last research record for it, the record commit included. The record is a commit trailer `Churn-research: <path>: <requirement> vs <requirement>`: it lives in history, so the retire commit that deletes the workstream file does not take it away (a `## Review` line would). A record that names no pair, or a pair (either order) an earlier record for that file named, restarts nothing. `ci_churn` names the record it counts from, and its red message names the trailer.
- `.agents/harness/selftest/ci-churn.sh` — cases: past the ceiling and no research record = red, as today; the same history with the record = counted from it, ci green; commits after the record past the ceiling again = red; a second record for the same pair (swapped) = still red; a record naming another file or no pair = still red; a new pair = counted from it.
- `.agents/docs/agent-selection.md` § Review churn — say what the record is and that the count restarts at it.

## Assumptions

- A1: `churn_top` counts `--no-merges` commits over `merge-base..HEAD` per file, skipping `docs/handover|plans|product` — evidence: `joharness.sh:churn_top` — confidence: high
- A2: nothing today lets a research step lower the count — evidence: `grep -n "research" joharness.sh` around `ci_churn` (manager quotes the output) — confidence: medium

## Out of scope

- Raising `JOHARNESS_CHURN_LIMIT` or its threshold. The bound is the human's.
- Letting the record restart the count more than once without a new conflicting pair: a second record for the same pair is churn again.

## Acceptance

- `./joharness.sh ci` — `ci: pass` (red: `ci: FAILED`).
- `./joharness.sh verify` — `0 failed` (red: a non-zero failed count).
- Each new selftest case that expects the restart FAILS on the merge base's `joharness.sh`: in a detached worktree at this head, copy `git show <merge base>:joharness.sh` over `joharness.sh`, run `.agents/harness/selftest.sh` whole, and name the red cases (`FAIL: <case>`) in the PR body. The working tree is never edited.
- Consumer side: after the next harness sync into a consumer, that consumer's `./joharness.sh ci` prints `ci: pass`.

## Where to look

- `joharness.sh:churn_top` — the count.
- `joharness.sh:ci_churn` — the verdict and its message.
- `.agents/docs/agent-selection.md:Review churn` — the rule the gate enforces.

## Traps

- Never relax a guard that just caught you: fix what made it misread (`.agents/docs/feedback.md`).
- A test for a fix must fail without it (Loop step 5).
- The session inside the churn cannot see it: the exit must need a record a reviewer can read, never a session's own say-so.
