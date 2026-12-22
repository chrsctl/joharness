---
plan: human-stop-keeps-fleet-off
urgency: normal
agent: opus
effort: high
needs: stop-and-limit-recovery
requirement: none
issue: 897
scope: shared:joharness.sh, .claude/settings.json, .claude/commands/keeper.md, shared:.claude/commands/orchestrator.md, shared:.agents/docs/orchestrator-reference.md, shared:.agents/docs/orchestrated.md, shared:.agents/harness/selftest/orchestrated.sh, shared:.agents/harness/selftest/reading-budget.sh
---

## Goal

Issue 897, the part a maintainer decided on 2026-12-22 (option 2, "Stop means
stop"): after a human's bare Stop of the orchestrator the keeper leaves it,
starts no successor, and sends one notification. Work resumes when the human
resumes it. Only a positive sign of a human Stop keeps the fleet off. A crash,
a usage limit, a reclaimed container and a lost wake recover as they do today.

## The signal

Claude Code runs an `Interrupt` hook when an interrupt ends the main turn
(https://code.claude.com/docs/en/hooks.md, read 2026-12-22; "Requires Claude
Code v2.1.335 or later"). Its `source` is `user` ("A person stops the turn, or
the request doesn't say who sent it, such as an Agent SDK `interrupt()`
call"), `session` ("Claude in another session stops the turn") or `system`.
Its `reason` is `stop`, `permission_denied`, `rewind` or `other`. Positive sign
= `source: user` AND `reason: stop`, in the orchestrator's own container.

| case | what it leaves | hook record |
| --- | --- | --- |
| human Stop | `Interrupt`, `user`, `stop` | written |
| another session's interrupt | `Interrupt`, `session` | none |
| usage limit, API error | `StopFailure`, not `Interrupt` (same page) | none |
| crash, process exit | the page: the hook "doesn't run while Claude Code is exiting" | none |
| idle container reclaimed | no turn in flight, so nothing is interrupted (inference) | none |
| lost or unarmed wake | no turn at all | none |

The session record of a web-app Stop, seen in an orchestrator session record
dated 2026-12-21: a `control_request` with `subtype: interrupt`, then a user
entry `[Request interrupted by user for tool use]`, then a `result` with
`subtype: error_during_execution`, `terminal_reason: aborted_tools`. Not used
as the signal: it names no sender, and a `result` entry is too large for the
keeper to read each hour.

## Scope

- `joharness.sh` — new subcommand `fleet`, git only, no GitHub API:
  - `fleet mark <session id>` / `fleet unmark`: write or remove
    `joharness-orchestrator` in `git rev-parse --git-dir`. A local file.
  - `fleet interrupted`: reads the hook JSON on stdin. Records only when
    `source` is `user`, `reason` is `stop` and the marker exists. Anything
    else, an unreadable input included: nothing, exit 0.
  - `fleet resume`, `fleet notified`: append that record.
  - `fleet state`: fetches, prints exactly one of `running`,
    `stopped <session id> <UTC> unnotified`,
    `stopped <session id> <UTC> notified`, `unreadable: <why>`.
  - Records are commits on the remote branch `fleet-stop`, pushed fast-forward
    only, never deleted or forced. Each keeps the tree of its parent (the
    first: `origin/main`), so the branch's net diff is empty. The message
    carries the record. A rejected push = one refetch and retry. The newest
    `stopped` or `resumed` time wins; `notified` marks the stop before it.
  - No remote branch = `running`.
- `.claude/settings.json` — `hooks.Interrupt`, matcher `user`, running
  `fleet interrupted`, `timeout` 25, a failure never surfacing (the shape of
  the guard entries already there). Core path: the manager's `human/<stem>`
  pull request (`.claude/commands/manager.md` §2).
- `.claude/commands/keeper.md` — step 2, before the LIVE and NOT LIVE
  decision: `fleet state`. `stopped … unnotified` = one `PushNotification`,
  then `fleet notified` (tool absent: report only, record nothing):
  `fleet stopped: you stopped orchestrator <id> at <UTC>; no successor. To
  resume: type "resume" in that session, or start a new /orchestrator
  session.` Either `stopped` form = report `fleet stopped: <id>`, end the
  turn: no `create_session`, no message to that session, no "did not start"
  push. `running` or `unreadable:` = today's steps unchanged. Step 1b still
  runs.
- `.claude/commands/orchestrator.md` and
  `.agents/docs/orchestrator-reference.md`:
  - Pass entry, ahead of every other check: `fleet state` naming this
    session as stopped = report it, arm nothing, do nothing else.
  - A turn a human typed in the stopped session that asks to go on, or orders
    fleet work: `fleet resume` first, then § Out-of-band arm. A question, or a
    stop, is answered and the fleet stays stopped.
  - § 0. Start step 3: after the title is taken, `fleet mark <own id>`; a
    session a current stop record names is not LIVE, so a new orchestrator
    takes over and retitles it; `fleet resume` is step 3's LAST act, after
    that retitle. The duplicate exit does none of the three.
  - RUN END, RETIRE and the duplicate exit: `fleet unmark`.
- `.agents/docs/orchestrated.md` — record the rule, the table above and both
  ways to resume.
- `.agents/harness/selftest/orchestrated.sh` — the tests under Acceptance.

## Assumptions

- A1: a Stop pressed in the web or mobile app reaches the hook as `source:
  user`, `reason: stop` — evidence: the hooks page's input table and the
  `control_request` record above; no run of the hook itself was observed —
  confidence: medium. Wrong = no record = today's recovery.
- A2: the cloud session's CLI is new enough — evidence: `claude --version` in a
  cloud session on 2026-12-22 printed 2.1.356 — confidence: high
- A3: `.claude/settings.json` `hooks` reaches consumers at sync — evidence:
  `.agents/scripts/sync-to-consumer.sh:only \`hooks\`` — confidence: high
- A4: a `fleet-stop` branch with no net change is not read as work by
  `dispatch`, the queue hook or `clerk` — evidence: none yet; Acceptance
  measures it — confidence: low
- A5: the hook runs where the session's git push works — evidence: a session
  pushes its own branches from the same container — confidence: medium

## Out of scope

- Reading session events to detect a Stop. They name no sender.
- Any change to what `Human says stop` does (§ Human stop): it still pauses the
  heartbeat.
- A Stop of a manager, keeper or role session. No marker there, no record.
- Re-arming a cut pass on a typed turn: `stop-and-limit-recovery` builds it;
  this plan only withholds it from a stopped session until it resumes.

## Acceptance

- Selftest, in a temporary clone with its own bare remote: after `fleet mark
  session_x`, each of these leaves `fleet state` = `running`: `source`
  `session`, `source` `system`, `reason` `permission_denied`, `reason`
  `rewind`, input that is not JSON, and a `user`/`stop` input with no marker.
- Same: marker plus `user`/`stop` = `stopped session_x <UTC> unnotified`;
  then `fleet notified` = `… notified`; then `fleet resume` = `running`; and
  `git push` was never given `--force` or `--delete`.
- Same: with a `fleet-stop` record present, `./joharness.sh dispatch` and
  `./joharness.sh clerk` print what they print without it, fetch lines aside.
- Each new selftest check prints `FAIL` with `joharness.sh` and the edited
  documents put back to `origin/main`.
- `./joharness.sh ci` — `ci: pass`; `./joharness.sh verify` — 0 failed.
- Consumer check (SHIPS): in a consumer synced to the merged head,
  `./joharness.sh fleet state` prints `running`, and `./joharness.sh ci` —
  `ci: pass`.
- For the human, written in the `human/` pull request body (no session can
  press Stop): after merging, press Stop on a running orchestrator, then
  `./joharness.sh fleet state` prints `stopped <id> <UTC> unnotified` or
  `notified`; `running` = A1 is wrong, reopen issue 897.

## Where to look

- `.claude/commands/keeper.md:NOT LIVE = this step` — where the check goes.
- `.agents/docs/orchestrator-reference.md:## 0. Start` — step 3.
- `.agents/docs/orchestrator-reference.md:## Human stop`.
- `.claude/settings.json:handover-guard.sh` — hook entry shape.
- `joharness.sh:clerk-noop-` — a record kept as a branch.

## Traps

- Fail toward recovery: every doubt, error or missing piece reads `running`.
- `stop-and-limit-recovery` edits the same Start step, Pass entry and
  Out-of-band arm: read what it merged before writing.
- Byte bounds (`.agents/harness/selftest/reading-budget.sh:rb_bound`): trim
  first; raise one only with the reason in its comment.
- Until the human merges the hook entry nothing records, which is today's
  behaviour. The pull request says `Refs #897` while it is unmerged.
