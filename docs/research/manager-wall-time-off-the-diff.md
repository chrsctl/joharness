---
research: manager-wall-time-off-the-diff
urgency: normal
agent: opus
effort: high
graduates: joharness.sh
---

## Question

In gx's manager sessions during the 12 h before 2026-12-03T05:35Z, which harness commands or gates spent wall time on work that could not change the merge verdict, and which of them say something they do not measure?

## Echo

gx ran 15 manager sessions in that window. 11 merged, 3 were still running and 1 was waiting. Most items took 2 to 5.5 h of wall time for diffs of one to a few files. The question is how much of that time went into harness machinery rather than the diff, and where the harness's own text sent the agent the wrong way. A fix belongs in canonical. A consumer's local copy is overwritten at the next sync.

## Sweep

`goal-directed`: every gx session whose title opens with `🔨 manager:` and that was active after 2026-12-02T17:35Z (15 sessions), the human-started session that spawned four of them, and the live orchestrator's state. Complete means every one of those transcripts was read for the user, assistant and result events in the window. The Go and web product work itself is out of scope.

## What would settle it

- **Yes, for a finding:** a harness code path or text, quoted from this checkout, plus a session measurement or one re-taken here, showing minutes spent or a red run that the diff could not change.
- **No:** every long wait traces to the diff's own suites, or to an agent mistake the harness text already warns against.

## Method

The second context was set up before any finding was weighed. The transcripts were read by four subagents. The reporter, who read no transcript, re-took every code claim against this checkout and in gx. The commands below are the reporter's own.

```
mcp list_sessions mine=true limit=100           # 2026-12-03T05:35Z; the 15 manager sessions
mcp list_events kinds=[user,assistant,result]   # per session, paged; by 4 subagents
cd gx && ./joharness.sh upstream <merge>        # the 11 merges of the window: 10 NOTHING TO REPORT,
                                                # PR2365 REPORT (review hung, shallow clone)
cd gx && git rev-parse --is-shallow-repository  # true; wc -l .git/shallow = 39
cd gx && git show --name-only --format= $(head -1 .git/shallow) | wc -l   # 3903
cd gx && git ls-files | wc -l                   # 4142
cd gx && timeout 120 ./joharness.sh review      # rc=124 at 120 s; printed only
                                                # "nothing to review yet (no commits past origin/main)"
cd joharness && sed -n '/^checks_gate() {/,/^}/p' joharness.sh   # ci then local-check
cd joharness && sed -n 2027,2035p joharness.sh  # the verdict hint
cd joharness && sed -n '/^fb_marker() {/,/^}/p' joharness.sh     # the verdict parser
cd joharness && sed -n '/^churn_top() {/,/^}/p' joharness.sh     # the churn count
cd joharness && sed -n 9627,9635p joharness.sh  # block_reason_ok
```

## Findings

Ordered by measured cost.

- **F1. `./joharness.sh review` takes tens of minutes in a shallow clone, even with nothing to review.**
  - Cost: ~120 min across 5 sessions. It also led to one verifier step being skipped.
  - Cause: `cmd_review` → `review_prior` → `fb_collect` runs before any test for whether there is a diff.
  - A cloud checkout is shallow (39 roots in gx). `git show` on a shallow root lists the whole tree as added: 3903 files for `02d829b88`. So `fb_fix_map` pairs each finding id with ~3900 paths. `fb_collect` then calls `fb_current_path` once per pair, in a bash loop that scans `ls-files` (4142 lines) for every path that no longer exists. A subagent's `bash -x` trace counted 8,889 of those calls in 40 s.
  - The cache works only when `JOHARNESS_FEEDBACK_CACHE` is set, and only once a run completes, so a run killed by a timeout leaves nothing.
  - Re-taken here: `timeout 120 ./joharness.sh review` in gx gave rc=124 with no commits on the branch.
  - Sessions:
    - go-worker-served: 30 min hung, then a 54 min run that printed only the depth line.
    - go-cli-env-injected: 30 min, then `timeout 300` rc=143.
    - web-chart-calendar-december-month: 11 min. The manager recorded "(verifier: clean pass … `review` hung)" but spawned no verifier.
    - web-timeline-bar-width-wait: ~30 min.
    - go-cli-tests-parallel: `timeout 200` rc=143.
  - `manager.md` §0.1 unshallows only on `authority` UNVERIFIED, and gx printed VERIFIABLE.

- **F2. `finish` runs the full local-check after `ci` has already failed.**
  - Cost: ~71 min in one session.
  - `checks_gate` sets `rc=1` on `ci: FAILED — not mergeable` and then calls `checks_local_check "$base"` anyway. A red `rc` writes no certificate, so that run can never be carried forward.
  - Session web-reasoning-answered-wrap, 19:55 to 21:07Z: `ci: FAIL (1: finding ids)`, then `local-check` with `elapsed 4279s; last line: local-check: pass`, then `finish: FAIL`.

- **F3. The `finding verdicts` hint prints a form its own parser rejects.**
  - Cost: ~4 to 7 min a session, in 3 sessions.
  - The hint at `joharness.sh:2033-2034` prints `- r2: <finding> — wontfix: <why>` and `- r3: <finding> — no change: <why>`.
  - `fb_marker` accepts only a trailing `(wontfix…)` or `(no change…)`, so the hinted line reads as `unmarked`.
  - Session go-row-fast, 22:48:41 to 22:52:13Z: four `ci` runs, trying four different spellings.
  - Related: the finding lints read the committed head, not the working tree, and `feedback.md` does not say so. go-worker-served needed 4 `ci` runs (03:30 to 03:33Z) and go-row-fast hit the same thing (22:51Z).

- **F4. Stopping `finish` leaves its suites running, and `finish` prints nothing until it ends.**
  - Cost: ~30 min plus ~70 min of killed runs.
  - `run_check` captures the output with `$(…)`, and local-check's log is an unnamed `mktemp`.
  - Session web-chart-calendar-december-month, 18:42Z: `/tmp/finish.log` was 0 bytes after 30 min.
  - In the same session, `ps` still showed `timeout -k 30 2760 scripts/crm-all.sh` from a `finish` that had been stopped, running beside the next `finish`'s local-check. Both had to be killed.
  - web-timeline-bar-width-wait: `finish` runs killed at 560 s and at 1 h, the second with an empty log.
  - `manager-reference.md` "Waiting on finish" does not say that a bound under `JOHARNESS_LOCAL_CHECK_MINUTES` kills the run without the suites under it.

- **F5. The churn gate cannot go green after the research step it asks for.**
  - `churn_top` counts the `--no-merges` commits touching one file over `merge-base..HEAD`. The count only rises.
  - `agent-selection.md` § Review churn prescribes "research step … then fix once". Doing that adds commits, and the gate stays red.
  - Session web-main-server-deployed: `churn browser_half.py rewritten in 12 commits (ceiling 10)`, then 13. The manager concluded that `finish` "needs `JOHARNESS_CHURN_LIMIT=0`".
  - The only exit is the override, and that override is the one meant for "genuine large rework".

- **F6. No block reason fits "local-check is longer than its bound".**
  - Cost: ~3 h of runs and ~8 h blocked.
  - `block_reason_ok` accepts money, credentials, product, interface, core path, conflict, hardware, github, stalled, respawns and defect.
  - Session go-worker-channels-poll-imap: two `finish` runs ended `local-check: FAILED — timeout after 5400s`, with 16 to 17 suites green and 0 red. The manager first wrote `next: local-check-bound:`, which `block_reason_ok` refuses, then `hardware:`.
  - The bound (`JOHARNESS_LOCAL_CHECK_MINUTES=90`) was below a measured full run (100+ min). A timed-out run keeps none of its green suites.

- **F7. The keeper is silent, so the orchestrator never retires, and nothing reports it.**
  - Cost: about 340 wakes with no swap.
  - The orchestrator session's wakes carry `pass=350 retire=yes`, against `JOHARNESS_ORCHESTRATOR_PASSES=6`. Each wake answers "needed no action", and its context had reached 393k.
  - The keeper session was last updated 2026-11-22.
  - `orchestrated.md` already says "Without an up-to-date heartbeat nothing swaps". No line reports a heartbeat or keeper that has been silent past N passes.

- **F8. A human control session acts as a second orchestrator, and the harness cannot see it.**
  - The iOS session "Open work and PRs review" spawned 6 managers, archived one, closed 5 issues and raised `JOHARNESS_LOCAL_CHECK_MINUTES`. It wrote that it "hadn't noticed" the keeper-run orchestrator.
  - Two managers held #2354 at once: one from the orchestrator from 11:07Z, one from the human session from 11:57Z. The second claimed without running `/who`, ran it at 12:10, and stood down at 12:13 (~15 min, $2.89). Its branch still waits for a release.
  - The "two orchestrators" check keys on session title, and this session's title does not match.
  - The orchestrator's ledger still lists #2023 as closed after the human reopened it at 05:33Z.
  - Related: `orchestrator-reference.md` § Relay accepts only text typed in the orchestrator's own turn. That pushed the human to bypass it twice: on 11-27, and in this window.

- **F9. A full `finish` costs 45 to 90 min while `origin/main` moves 5 to 40 commits an hour.**
  - 6 of 11 merges needed a second `finish` (OUTRUN or IN REACH). CATCH-UP then took 30 to 60 s, so that path works.
  - Two places cost a full lap:
    - `checks_outrun` printed `OUTRUN … past JOHARNESS_CATCHUP_COMMITS or has no certificate` without saying which. The cause was that #2367 had changed `local-check` itself (web-reasoning-answered-wrap, 22:19Z, 44 min).
    - The orchestrator told managers to run `local-check` alone as a "warm-up", and that writes no certificate: ~50 min in go-worker-agent-purchase, also ordered in go-deliver-oracle-clock. No doc says only a full `finish` certifies.

- **F10. The Stop hooks demand a commit while a verifier or plan-checker is reading the tree.**
  - Session go-row-fast, 22:20:44Z: commit `ba24cfcdf` landed mid-verifier, and the verifier reported "The head moved during my run".
  - Session go-worker-served, 01:41:49Z: the same during plan-check round 1, which the plan-checker recorded as its finding 1.
  - `subagents.md` says the tree holds still while a verifier lives. The handover guard's text names no exception.

### Unblocks a human did by hand

The source is the two human control sessions in gx ("Open work and PRs review", 12-02 08:13Z to 12-03 05:33Z, and "go-flip plan check against go-reasoning-calibration"), read in full by a subagent. Only the mechanical unblocks are kept here. Sign-off on a visual change, the go-flip hold itself, and how much to spend on speed-ups are the human's to decide and are left out.

- **F11. The red-base hold blocks the fix of the fix.**
  - Wait: 1.4 h, ended by a human override.
  - Dispatch's `dfix` loop (`joharness.sh` ~10548) lets a plan spawn under `HOLD — red base: #N` only when `plan_names_issue` matches #N.
  - In gx, the #2354 fix's manager parked on #2361. #2361's fix plan (`go-workflows-offered-serial`) names #2361, not #2354, so it was held behind the very fix that waited on it.
  - At 16:02Z the human ordered a spawn "overriding that hold". Both fixes merged together as #2364 at 17:40Z.
  - `orchestrated.md` only says STUCK tells the human.
  - Proposal: dispatch counts as a fix any plan naming an issue on which a red-base fix's own manager is `PARKED` (the transitive closure).

- **F12. Issues fixed on main stay open for 6 to 12 days.**
  - The human closed five by hand: #2039, #2146, #2047, #2023 and #2260. Managers kept citing them as "red on main".
  - #2023 had to be reopened two minutes later, because CRM5020 went red again on 12-02.
  - The clerk's verdict pass reads only issues newer than its `last read`.
  - Proposal: the clerk sweeps issues whose plan has retired, and closes one only when no session has cited it red since the merge.

- **F13. A manager that finds its item owned by another plan leaves its claim behind.**
  - Wait: 3.3 h until a human ran `release --human claude/deliver-oracle-clock`.
  - A plain `release` refused because the claim was neither stale nor done.
  - Proposal, in `manager.md`: write `status: abandoned` before exit when another branch owns the item.

- **F14. A plan check waiting on a `deferred:` hold sits on the human list.**
  - Wait: ≥2.6 h. The orchestrator listed "go-flip needs a plan check" as a human item from at least 03:12Z.
  - The human then spawned the check, and routed its findings: plan defects to a manager, unowned routes to a clerk.
  - Proposal: when a `deferred:` hold states a re-verify condition, the orchestrator spawns the plan-check manager itself.

- **Not a harness gap.** The web-main manager sat ~4 h at `LOOP?` (churn 12) while the orchestrator repeated "not respawning: human-blocked". `orchestrator.md` §2 already puts the `LOOP?` row above HELD BY HUMAN, so this was the orchestrator misapplying the table. It is noted beside F7, because a long-lived orchestrator at 393k context is the likely cause.

Dropped from this node: 4 observations that are agents' own mistakes or unrelated to canonical.
- Lost logs, and a `go` row run without a blob store.
- Opening PRs with `gh api` rather than the GitHub MCP server. That is the environment.
- Fable building after its research step. The respawn prompt set no hand-off, which is the human's choice, not a harness rule broken by the harness.
- An issue filed for a branch-only defect (#2372): an agent misread of `product.md` § Defect.

## Consequence for the queue

These are proposals, one plan each, and canonical decides:

- `joharness.sh` `cmd_review`/`review_prior`/`fb_collect`: return before `fb_collect` when there is no diff, and leave shallow-root commits out of `fb_fix_map`, or treat a shallow root as unknown. Optionally cache `ls-files` once per run. The same path likely slows `feedback`. (F1)
- `checks_gate`: skip `checks_local_check` once `ci` or `verify` has set `rc=1`, and say so in one line. (F2)
- `lint_finding_markers` hint: print the parenthetical forms `fb_marker` accepts. `feedback.md`: say that the lints read HEAD. (F3)
- `checks_bounded`/`run_check`: put the suites in a process group killed with the caller, and print the local-check log path as it starts. `manager-reference.md` "Waiting on finish": bound `finish` at no less than `JOHARNESS_LOCAL_CHECK_MINUTES` + margin. (F4)
- `ci_churn`: count from the research-step commit once one is recorded, or name the research record as the exit. `agent-selection.md` § Review churn to match. (F5)
- `block_reason_ok` and `manager.md` §3: either accept a reason for a check that exceeds its bound, or state which existing reason covers it. (F6)
- `dispatch`/orchestrator wake: a line when `retire=yes` has stood more than N passes with no successor, telling the human the heartbeat is dead. (F7)
- `orchestrated.md`: a role for a human-started control session, or a dispatch line that sees managers whose parent is not the orchestrator. (F8)
- `checks_outrun`: print which condition refused the catch-up. `consumer-repos.md` § Local checks: one line that only a full `finish` certifies. (F9)
- Handover Stop guard: name the live-subagent exception, or point to `subagents.md`. (F10)

## Verification

The reporter checked from a context that read no transcript.

- **F1** GROUNDED: re-taken in gx (rc=124 at 120 s; 39 shallow roots; 3903 files on a shallow root) and read in `fb_collect`/`fb_current_path`. Per-session minutes WEAK, from session records.
- **F2** GROUNDED: `checks_gate` read. Calling `checks_local_check` after the `ci: FAILED` branch is visible in the code. The 71 min is WEAK, from a session record.
- **F3** GROUNDED: `joharness.sh:2033-2034` against `fb_marker`'s regex, read. The minutes are WEAK.
- **F4** WEAK: session records only. That `run_check` captures output with `$(…)` is GROUNDED; that no kill reaches the process group is not re-taken.
- **F5** GROUNDED: `churn_top` read (`merge-base..HEAD`, `--no-merges`). The session's counts are WEAK.
- **F6** GROUNDED: `block_reason_ok` read. The session timings are WEAK.
- **F7** WEAK: session records. The "nothing swaps" text in `orchestrated.md` is GROUNDED.
- **F8** WEAK: session records.
- **F9** WEAK: session records. The catch-up's speed matches its design.
- **F10** WEAK: session records.
- **F11** GROUNDED: the `dfix`/`plan_names_issue` gate read in `joharness.sh`. The gx timeline is WEAK.
- **F12** to **F14** WEAK: session records.
- The `LOOP?` row order is GROUNDED: `orchestrator.md` §2 table read.

## Graduates to

`joharness.sh`, because F1 to F6 and F9 are code paths in it. The doc lines for F4, F5, F7, F8 and F10 land beside those code changes in `.agents/docs/`. A plan for each finding names its own file.
