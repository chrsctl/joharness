---
plan: keeper-update-failed
urgency: normal
agent: sonnet
effort: high
needs: none
requirement: none
issue: 885
scope: shared:.claude/commands/keeper.md, shared:.agents/harness/selftest/reading-budget.sh, shared:.agents/docs/orchestrated.md, shared:.agents/harness/selftest/orchestrated.sh
---

## Goal

A consumer's harness drifts unnoticed when its update workflow cannot run:
chrsctl/gx's `update.yml` failed for weeks and nothing told anyone (issue
885). Maintainer's answer on the issue (option 2): the keeper notifies the
human once when the update workflow's last run failed.

## Scope

- `.claude/commands/keeper.md` —
  - `## Tools`: the GitHub MCP `actions_list`.
  - `## Run`: a check numbered `1b`, after step 1 and before step 2 (step 2
    ends the turn on LIVE), run on hourly and doorbell wakes (say "steps 1 to
    3" still covers it). Skipped on the register wake, in the canonical (`git
    show origin/main:joharness.conf` carries `JOHARNESS_CANONICAL=1`) and
    where `origin/main` has no `.github/workflows/update.yml`. Read the newest
    run of `update.yml` with status `completed` only, one result.
    Conclusion `failure`, `startup_failure` or `timed_out` =
    `PushNotification` `harness update failing: update.yml run <id>
    <conclusion>; read the run's log`. No remedy in the push: a run also fails
    on purpose (consumer files AHEAD of canonical), where a hand sync fails
    too.
  - Once per outage: no push if an earlier wake already sent it and no wake
    since has read a successful newest run. The wake's report line names the
    failing run's id while it fails. A compaction may forget and push once
    more: accepted.
  - No completed run = nothing.
  - Unread = tool absent (`ToolSearch` finds none), or a call refused or
    erroring: named in the report line. Two wakes in a row unread =
    `PushNotification` `harness update unchecked: <why>`, once; reset by a
    wake that reads a run list. One unread wake alone pushes nothing.
  - The check never ends the turn and never stops steps 2 and 3.
- `.agents/docs/orchestrated.md` — the keeper's section: one short paragraph,
  what it reads and why.
- `.agents/harness/selftest/orchestrated.sh` — needles for the check and its
  once-per-outage rule in `keeper.md`.
- `.agents/harness/selftest/reading-budget.sh` — only if `keeper.md` passes
  its bound (7643 bytes; 6203 on 2026-12-21) after trimming: raise the counted
  size and say why in the comment.

## Assumptions

- A1: no role reads the update workflow's runs today — evidence: `grep -rn
  'actions_list\|list_workflow' .claude/commands` prints nothing —
  confidence: high
- A2: a job refused for billing ends as a completed run with conclusion
  `failure` — evidence: issue 885's run messages; not re-read here (another
  repository) — confidence: medium
- A3: a keeper session has the GitHub MCP actions tool — evidence: none here;
  confirm from a keeper's tool list; absent = the `unchecked` push is what
  ships, and the pull request says so — confidence: low
- A4: one run object is small enough to read hourly into the keeper's context
  — evidence: `.agents/docs/orchestrated.md:is too large` (the standard it
  must meet; measure one result) — confidence: medium

## Out of scope

- Comparing harness versions with canonical, or any fetch of canonical
  (option 1, not chosen).
- Running or re-running the workflow, or a sync, from the keeper.
- Editing `.github/workflows/update.yml`: a core path, and consumer-own.
- A schedule GitHub has disabled: the newest run stays `success`.
- A manual-cadence rule for `JOHARNESS_CHECKS=local` consumers (option 3).

## Acceptance

- `grep -c 'harness update failing' .claude/commands/keeper.md` — 1 or more.
- The new selftest needles fail on the unchanged `keeper.md` and pass after
  the edit.
- Consumer check (SHIPS): in a consumer synced to the merged head,
  `./joharness.sh ci` — `ci: pass`, and `grep -c 'harness update failing'
  .claude/commands/keeper.md` — 1 or more.
- `./joharness.sh ci` — `ci: pass`; `./joharness.sh verify` — 0 failed.

## Where to look

- `.claude/commands/keeper.md:## Tools` — how an absent or refused call is
  reported.
- `.claude/commands/keeper.md:no orchestrator: keeper spawn refused` — the
  once-per-outage wording to follow.
- `.agents/harness/selftest/reading-budget.sh:rb_bound keeper.md` — the byte
  bound.

## Traps

- Harness commands never call the GitHub API: the read is the session's MCP
  tool, never `joharness.sh`.
- The keeper's context persists: one-line report, no run list kept.
- `successor-cover-wake` also edits `keeper.md`, `orchestrated.md` and the
  selftest; `clerk-verdict-per-issue` also edits the selftest. All three may
  edit `reading-budget.sh`.
