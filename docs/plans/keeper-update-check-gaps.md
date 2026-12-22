---
plan: keeper-update-check-gaps
urgency: normal
agent: sonnet
effort: high
needs: none
requirement: none
issue: 915
scope: shared:.claude/commands/keeper.md, shared:.agents/docs/orchestrated.md, shared:.agents/harness/selftest/orchestrated.sh, shared:.agents/harness/selftest/reading-budget.sh
---

## Goal

The keeper tells the human when a consumer's update workflow stops working
(issue 885). Two gaps remain (issue 915): a keeper with no `actions_list`
tool never reads a run, and a schedule GitHub has disabled keeps its last
run `success` for ever.

## Scope

- `.claude/commands/keeper.md` step `1b` and `## Tools`:
  - read the newest run with `actions_list`; no such tool found = read it
    with `gh api 'repos/<owner>/<repo>/actions/workflows/update.yml/runs?branch=main&status=completed&per_page=1'`
    (`<owner>/<repo>` from `git remote get-url origin`). Only when both fail
    is the run "Unread", handled as today.
  - newest completed run has conclusion `success` and its `created_at` is
    more than 35 days before now (`date -u`) = note the run id and
    `PushNotification` `harness update stale: update.yml last ran <created_at>;
    check its schedule`, once per outage, same once rule as the failure push.
    35 days = longer than a monthly cron; a consumer may edit the cron.
- `.agents/docs/orchestrated.md`, the paragraph **The keeper also reads the
  update workflow** — say both; replace the sentence `Not seen: a schedule
  GitHub disabled ...`. Fix the keeper row of the reads table if it needs it.
- `.agents/harness/selftest/orchestrated.sh` — pin the two new clauses beside
  the `issue 885` needles.
- `.agents/harness/selftest/reading-budget.sh` — move `keeper.md`'s bound only
  if `ci` reds on it, with a dated reason in the comment above.
- Pull request body: one line flagging that step `1b` now allows `gh api`
  where `.agents/harness/AGENTS.md` step 7 says sessions use the GitHub MCP
  server, for the human to veto.

## Assumptions

- A1: a cloud session can lack `actions_list` — evidence:
  `ToolSearch("+actions_list github")` returned no match in the clerk session
  of 2026-12-22, and issue 915 reports the same from a manager — confidence: high
- A2: a keeper session lacks it too — evidence: none; the gx keeper's wakes
  of 2026-12-22 (15:48 to 18:48 UTC) made no `actions_list` or `ToolSearch`
  call at all — confidence: low. The fallback is right either way.
- A3: `gh api` reads this endpoint from a cloud session — evidence: the call
  above on `chrsctl/joharness` printed run `50822792504 success
  2026-12-21T14:30:32Z` — confidence: high
- A4: a disabled schedule leaves the newest run unchanged — evidence:
  `.claude/commands/keeper.md`, step `1b` reads the last run only; plan
  `keeper-update-failed` put it out of scope — confidence: high

## Out of scope

- Reading the workflow's `state` or its cron line. The age of the last run
  covers it.
- A remedy in the push text: the workflow also fails on purpose.
- A keeper that skips step `1b` or does not read `keeper.md` whole: a
  different fault, not this issue.
- Any other role's GitHub access.

## Acceptance

- `./joharness.sh ci` — `ci: pass`; `./joharness.sh verify` — 0 failed.
- `.agents/harness/selftest.sh` — exit 0, `0 failed`; each new needle is red
  with the `keeper.md` change reverted.
- `gh api 'repos/chrsctl/joharness/actions/workflows/update.yml/runs?branch=main&status=completed&per_page=1' --jq '.workflow_runs[0].created_at'`
  — prints one timestamp.
- Consumer check (SHIPS): in a consumer synced to the merged head,
  `./joharness.sh ci` — `ci: pass`, and `.claude/commands/keeper.md` holds
  `harness update stale`.

## Where to look

- `.claude/commands/keeper.md:actions_list` — `## Tools` and step `1b`.
- `.agents/harness/selftest/orchestrated.sh:issue 885` — the needle list.
- `.agents/docs/orchestrated.md:The keeper also reads the update workflow` —
  the why.
- `.agents/harness/selftest/reading-budget.sh:keeper.md` — the size bound.

## Traps

- Step `1b` never ends the turn: every note goes on the end of step 2's or
  3's line.
- The keeper reads no queue and writes nothing to GitHub: the fallback is one
  GET.
- `answered-block-wakes`, `blocked-question-has-an-item`,
  `stop-and-limit-recovery` and `split-reaches-a-manager` also edit
  `selftest/orchestrated.sh`; merge the base before finish.
