---
workstream: keeper-update-failed
status: in-progress
branch: claude/keeper-update-failed
pr: none
plan: keeper-update-failed
issue: 885
session: https://claude.ai/code/session_01J1YMK2xxJyJeqc5xCwZG8t
agent: sonnet
updated: 2026-12-22
next: Record the edge review, then retire and open the pull request
---

## Goal

The keeper notifies the human once when a consumer's update workflow's last
run failed (issue 885, option 2).

## Decisions

- A1: confirmed — `grep -rn 'actions_list\|list_workflow' .claude/commands` printed nothing but the new keeper.md lines (2026-12-22).
- A2: unverified — issue 885's run messages are another repository's; `startup_failure` and `timed_out` are listed too.
- A3: unconfirmed, evidence against — this cloud manager session has no `actions_list` (`ToolSearch("+actions_list github")`: no match, 2026-12-22). A keeper's tool list is not visible from here. Built as planned: absent = the `unchecked` push; the pull request says so. No `gh api` fallback: not in the plan, flag for human.
- A4: unverified — one REST run object is 12517 bytes (`gh api 'repos/chrsctl/joharness/actions/runs?status=completed&per_page=1' | wc -c`, 2026-12-22), about 1.8x keeper.md, read hourly into a compacting context. MCP result size not measured (no tool).
- No worker fan-out: four small prose/needle edits, each needle tied to the exact wording.

## Rejected

## Review

- r1: (verifier) push string wrapped, plan's acceptance grep printed 0; code-review found the same (fixed)
- r2: (verifier) step 1b's run id and unread note lost behind step 2's and 3's one-line reports (fixed)
- r3: (verifier) A4 recorded as confirmed by a measurement that does not confirm it (fixed)
- r4: newest run of any branch: a dispatched work-branch run pages falsely or ends an outage (fixed)
- r5: orchestrated.md role tables omit the keeper's new reads (fixed)
- r6: orchestrated.md paragraph told the incident, against caveman.md Status quo (fixed)

- r7: a keeper's `actions_list` is unconfirmed (wontfix: not visible from here, plan names the MCP tool only; #915)
- r8: a disabled schedule is not seen (wontfix: out of the plan's scope; #915)
- r9: (verifier) pass over 95d11d13..9039093c: 1 finding (no change)
- r10: (verifier) A4 measured through `gh api`, not the MCP server (no change: this session has no GitHub MCP, the environment names `gh api`)

## Blockers

None.

## Where to look

- `.claude/commands/keeper.md` — `## Tools`, `## Run`.
