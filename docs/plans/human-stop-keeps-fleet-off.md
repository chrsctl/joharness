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

One remote branch, `fleet-stop`, holds the state. Each record is a commit,
pushed fast-forward only, never forced or deleted, keeping its parent's tree
(the first: `origin/main`'s), so the net diff is empty. The subject is the
record: `fleet: held <session id> <UTC>`, `released …`, `stopped …` or
`notified …`. Commit order decides, never a time from another machine. `<UTC>` carries
sub-second digits (`date -u +%FT%T.%NZ`). The
state is the newest record that is not `notified`: `stopped` = stopped (notified
if a `notified` is newer), anything else and no branch = running.

- `joharness.sh` — new subcommand `fleet`, git only, no GitHub API. A
  session's own id is `CLAUDE_CODE_REMOTE_SESSION_ID` with `cse_` read as
  `session_`; no marker file.
  - `fleet hold`, `fleet release`, `fleet notified`: append that record. A
    rejected push = one refetch and retry; then exit non-zero and say why.
  - `fleet interrupted`: reads the hook JSON on stdin and notes its start time
    first. Writes `stopped` only when `source` is `user`, `reason` is `stop`,
    and the newest `held|released|stopped` record is `held` by this session
    with a time before that start (a later `hold` by the same container means
    the human already resumed). Anything else, unreadable input included:
    nothing, exit 0. A retried push re-reads all of this.
  - `fleet state`: fetches, prints `running`, `stopped <id> <UTC>
    unnotified|notified`, or `unreadable: <why>`.
- `.claude/settings.json` — `hooks.Interrupt`, matcher `user`, running
  `fleet interrupted`, `timeout` 25, a failure never surfacing (the shape of
  the guard entries already there). Core path: the manager's `human/<stem>`
  pull request (`.claude/commands/manager.md` §2).
- `.claude/commands/keeper.md` — step 2, before the LIVE and NOT LIVE
  decision. Read the branch with git alone, never `joharness.sh`: a running
  keeper never fast-forwards its checkout. `git ls-remote --exit-code origin
  refs/heads/fleet-stop` rc 2 = running; else `git fetch origin fleet-stop`
  and `git log --format=%s -20 FETCH_HEAD`. Stopped and not notified = append
  the `notified` record with git (commit-tree on the tip's tree, plain push),
  and only when that push succeeds, one `PushNotification` (tool absent:
  report it):
  `fleet stopped: you stopped orchestrator <id> at <UTC>; no successor. To
  resume: type "resume" in that session, or start a new /orchestrator
  session.` Either stopped form = report `fleet stopped: <id>`, end the turn:
  no `create_session`, no message to that session, no "did not start" push. A
  failed read = today's steps (a successor checks again at its Start). Step
  1b still runs.
- `.claude/commands/orchestrator.md` and
  `.agents/docs/orchestrator-reference.md`:
  - EVERY turn no human typed in (pass wake, cover wake, manager message,
    finished background command): first `fleet state`; stopped naming this
    session = report it, do nothing else.
  - A turn a human typed that asks to go on or orders fleet work, in a
    session titled exactly the live orchestrator title OR named by the current
    stop record: `fleet hold` first, whatever else it reads, then § Out-of-band
    arm. It fails = tell the human `not resumed: <why>`, arm nothing. A
    retired or duplicate session never holds. A question, or a stop, leaves
    the record.
  - § 0. Start: stopped, and `get_session` on itself shows a
    `parent_session_id` (a keeper or a self-swap made it) = report `fleet
    stopped`, retitle retired, arm nothing. Only an orchestrator with no
    parent, one a human started, passes a stopped record. Right after the
    title is taken (never later: a first turn that dies must not leave the
    stop standing): `fleet hold`. A session the stop record named, read before
    that hold, stays not LIVE for the rest of this start, so it is retitled.
  - The FROZEN fence: `fleet hold` BEFORE `interrupt_session`, so the fenced
    session no longer holds the record and its hook writes nothing.
  - Any OTHER `hold` (every pass past the duplicate checks whose newest record
    is not `held` by this session: a run older than this change, a rolled-back
    RETIRE) and every `hold` of a session with a parent first re-reads the
    record: newest `stopped`, whoever it names = write nothing, report `fleet
    stopped`, arm nothing.
  - RUN END and the duplicate exit: `fleet release`, only where this session
    holds the newest `held`. RETIRE: nothing; the successor's `hold` follows.
- `.agents/docs/orchestrated.md` — record the rule, the table above and the two
  ways to resume. Un-pausing the heartbeat is not one of them.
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
  `dispatch`, `clerk`, `who` or the queue hook — evidence: this plan's review
  pushed one in a scratch clone and their output did not change — confidence:
  medium
- A5: the hook runs where the session's git push works and sees
  `CLAUDE_CODE_REMOTE_SESSION_ID` — evidence: a session's shell carries it,
  `cse_` plus the id `get_session` gives — confidence: medium
- A6: an `interrupt_session` from this fleet reads `source: session` —
  evidence: the page's table; not observed — confidence: medium. The one call
  on an orchestrator (FROZEN fence) is covered in Scope either way.
- A7: a session a human started has no `parent_session_id`, one a session
  made has one; read it off a human-started orchestrator before building — evidence: `list_sessions` rows on 2026-12-22 — confidence:
  medium

## Out of scope

- Reading session events to detect a Stop. They name no sender.
- Any change to what `Human says stop` does (§ Human stop): it still pauses the
  heartbeat.
- A Stop of a manager, keeper or role session. Such a session never holds the
  record, so nothing is written.
- Re-arming a cut pass on a typed turn: `stop-and-limit-recovery` builds it;
  this plan only withholds it from a stopped session until it resumes.

## Acceptance

- Selftest, temporary clone with its own bare remote and a set
  `CLAUDE_CODE_REMOTE_SESSION_ID`: after `fleet hold`, each of these leaves
  `fleet state` = `running`: `source` `session`, `source` `system`, `reason`
  `permission_denied`, `reason` `rewind`, input that is not JSON.
- Same: `user`/`stop` with no record, or after another session's `hold`, or
  after `release` = `running`.
- Same: `hold`, `user`/`stop` = `stopped … unnotified`; `notified` = `…
  notified`; `hold` = `running`, all inside one second as well. No `git push`
  carries `--force` or `--delete`.
- Same: a `hold` recorded after the hook's start time leaves `running`.
- Needles, too: the typed-resume title condition, the hold before the fence,
  and the no-hold-over-a-stop rule.
- Selftest needles, one each: the keeper's git read and its stopped exit; the
  every-turn check; the typed resume; the Start exit for a session with a
  parent.
- Those new checks print `FAIL` with `joharness.sh` and the edited documents
  put back to `origin/main`.
- With a `fleet-stop` branch present, `./joharness.sh dispatch` and
  `./joharness.sh clerk` print what they print without it, fetch lines and
  ages aside (this one passes on `origin/main` too: it guards A4).
- `./joharness.sh ci` — `ci: pass`; `./joharness.sh verify` — 0 failed.
- Consumer check (SHIPS): in a consumer synced to the merged head,
  `./joharness.sh fleet state` prints `running`, and `./joharness.sh ci` —
  `ci: pass`.
- For the human, written in the `human/` pull request body (no session can
  press Stop): after merging, press Stop on a running orchestrator, then
  `./joharness.sh fleet state` prints `stopped <id> <UTC> unnotified` or
  `notified`; `running` = A1 or A5 is wrong, reopen issue 897.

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
