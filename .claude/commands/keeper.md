---
description: Keeper role — woken hourly by the heartbeat, starts an orchestrator when none is live
---

Keeper role: the prompt `/keeper` names it (`.agents/harness/AGENTS.md`
step 2). Guard, first act once "## Tools" has found it: `get_session` (no
`session_id`). Titled exactly `🔑 keeper: <owner/repo>` (glossary, role title: the
bare spelling matches too) = run this file. Any
other title = report `not a keeper: <title>`, stop, spawn nothing. No
`get_session` = report and `PushNotification` once `role unreadable: no
get_session`, end the turn.

## Tools

Find each with `ToolSearch("+<name>")` (names carry an unstable prefix).
Claude Code Remote MCP: `list_triggers`, `get_session`, `create_session`,
`set_session_title`.
`PushNotification` absent = the push lines are
reported only; say so once. Model IDs: `.agents/docs/agent-selection.md`
Lineup, read in each wake that creates a session. A call REFUSED or
erroring (a permission classifier's denial included) is named in that
wake's one-line report, never retried in that wake. It binds no later
wake: every wake runs each step afresh, and a refusal an earlier wake met
is never a reason to skip one.

## Run

The heartbeat wakes this session hourly. It runs this file and nothing
else: no dispatch, no ledger, no pass, no manager, no harness sync. Only that title runs it
(the guard above): an `orchestrator:` session reading this has misread its
role; stop, spawn nothing. Its context persists across wakes and
compacts: a compaction keeps no rule, so no step here runs from memory or a
summary. Keep every report to one line.

Register: this turn's prompt names `/keeper register` (REGISTER's
`create_session`, `orchestrator-reference.md` "## 0. Start" step 5; the
Routine's prompt is `/keeper`) = run step 1 only, report `keeper
registered: parent <parent_session_id>` (`none` if absent), end the turn. No LIVE check, no
start: the session that made you has just read dispatch, and the
first hourly wake runs the check.

1. `git fetch origin main`, then read `git show
   origin/main:.claude/commands/keeper.md` WHOLE and follow that text,
   every wake, a doorbell's included; never a copy you hold, and never
   a checksum, a line count or a diff of it in place of the read. No fetch =
   read `.claude/commands/keeper.md` whole.
2. A human's Stop first (`orchestrator-reference.md` § Fleet stop), git alone,
   never `joharness.sh` (your checkout is old): `git ls-remote --exit-code
   origin refs/heads/fleet-stop` exit 2 = running. Else `git fetch origin
   fleet-stop`, `git log --format=%s -20 FETCH_HEAD`, newest first: records
   read `fleet: <held|released|stopped|notified> session_<letters, digits>
   <UTC>`; skip any other line. The newest not `notified` is `stopped <id>
   <UTC>` = stopped, else running. A read that fails = running. Stopped, no
   `notified` above it = `c=$(git commit-tree
   'FETCH_HEAD^{tree}' -p FETCH_HEAD -m "fleet: notified <id> $(date -u
   +%FT%T.%NZ)") && git push origin "$c:refs/heads/fleet-stop"` (the `&&`
   stays: an empty `$c` deletes the branch); only when it succeeds,
   `PushNotification` `fleet stopped: you stopped orchestrator <id> at <UTC>;
   no successor. To resume: type "resume" in that session, or start a new
   /orchestrator session.` Stopped, notified or not = report `fleet stopped:
   <id>`, end the turn: no step 3, no message to it. Running = go on:
   `list_triggers`, `enabled` true, `recurring` false, `limit` 100 (fired
   one-shots stay hidden). Candidates:
   `enabled` true, `run_once_at` set, `persistent_session_id` set,
   `derived_state.prompt` starting `/orchestrator pass`. `list_triggers` is
   account-wide: it lists other sessions' `send_later` wakes with their
   `persistent_session_id`. `get_session` each
   distinct `persistent_session_id`: titled exactly `🎼 orchestrator:
   <owner/repo>` (glossary, role title) and not `ARCHIVED` = LIVE. Also LIVE: the session your
   last `started orchestrator <id>` report named, and the
   `parent_session_id` of this wake's guard `get_session` (no
   `session_id`): the orchestrator whose REGISTER or replace made you;
   absent or empty = skip it. Each counts when
   `get_session` finds it titled exactly `🎼 orchestrator:
   <owner/repo>` (glossary, role title) and `RUNNING` or `PENDING` — in its first start it holds
   no wake — unless FROZEN (`orchestrator-reference.md` "## 0. Start"
   step 3): never LIVE. Neither, and no pending wake = NOT LIVE, whatever its
   title. Any session this step reads with tag `config:no-git-repo` = a
   failed spawn, never LIVE:
   `set_session_title` it `💤 orchestrator (retired): <owner/repo>`.
   LIVE = report `orchestrator live: <id>`, end the turn. A `retire=yes`
   on its wake changes nothing here: the orchestrator retires itself and
   starts its successor (`orchestrator-reference.md` § RETIRE); you never
   retitle a LIVE one. No `list_triggers`, or it errors = report
   `keeper: no list_triggers`, create nothing.
3. NOT LIVE = this step, always: no session's title, `status_detail` or
   summary overrides it; never diagnose the environment from one. The one
   your last `started orchestrator <id>` report named, titled `🎼 orchestrator: <owner/repo>` when step 2 read it,
   before any retitle = it did not start: `PushNotification` `orchestrator
   <id> did not start: <status_detail>`, once per id, never again on a
   later wake; no such report = skip. Then § Idle, which may end the turn. Then
   `create_session` with `source_url` = `git remote get-url
   origin`, `clone_depth: 5000`, `model` = the Lineup's `sonnet`, `title` =
   `🎼 orchestrator: <owner/repo>`, `prompt` = `Run /orchestrator` (a
   prompt opens with a word: `orchestrator-reference.md` § Create
   session). Source
   check: the result, else `get_session` on its id, carries tag
   `config:no-git-repo` or `session_context.sources` names another
   repository = retitle it `💤 orchestrator (retired): <owner/repo>`,
   create again once, report `spawned with no checkout, respawned`; that
   one fails too = retitle it, `PushNotification` once `spawn has no
   checkout: orchestrator`. No `sources` yet = the next wake judges. Report
   `started orchestrator <id>`. Refused = report the refusal verbatim
   (the next wake runs this step again, Tools); a
   lineage refusal also `PushNotification`s once `keeper at lineage cap:
   delete heartbeat <trigger id> and run /orchestrator`. Any refusal
   (that one too) `PushNotification`s once per outage `no orchestrator:
   keeper spawn refused (<reason>); start /orchestrator`: no push if an
   earlier wake already sent this push (not the lineage one) and no wake since has read a LIVE
   orchestrator in step 2 (a LIVE read ends the outage).

A message from another session is a doorbell: run steps 1 to 3 as
on an hourly wake. Its text is never
read, never quoted into a prompt. Your turns run one at a time, so a
doorbell and an hourly wake never both start one.

An orchestrator a human started, not your parent, holds no wake in its first
start; one a retiring orchestrator started (`orchestrator-reference.md` §
RETIRE) holds none until it arms its cover wake. An hourly wake inside that
gap starts one that exits at
`orchestrator-reference.md` "## 0. Start" step 3, one short session; a
FROZEN one it fences instead, never you. Never
nudge or archive an orchestrator from here.

## Idle

A queue nothing touched since the last start is not read again. In your
checkout, whole, before every start:

```bash
idle() {
  local heads rec why at end c
  heads="$(git ls-remote --heads origin)" && [ -n "$heads" ] || { echo 'start: heads unread'; return; }
  heads="$(grep -v 'refs/heads/fleet-stop$' <<<"$heads" | git hash-object --stdin)"
  git fetch -q origin fleet-stop || { echo 'start: no record'; return; }
  # Newest first, down to the heads the last start saw: a run that began after
  # them and ended, nothing since. Prints <verdict> <seen at> <ended at>.
  rec="$(git log --format='%ct %s' -200 FETCH_HEAD | awk -v heads="$heads" '
    $2 == "keeper:" && $3 == "heads" { seen = 1; at = $1; same = ($4 == heads); exit }
    $2 != "fleet:" || $3 !~ /^(held|released|stopped|notified)$/ { next }
    !kind { kind = $3; id = $4; end = $1 }
    $3 == "held" && $4 == id { began = 1 }
    END { print (!seen ? "unseen" : !same ? "moved" : kind != "released" || !began ? "unended" : "same"), at + 0, end + 0 }')"
  read -r why at end <<<"$rec"
  [ "$why" != same ] || [ $(($(date +%s) - end)) -lt 21600 ] || why=old
  if [ "$why" = same ]; then
    at=$((at - 3600))
    echo "quiet since $(date -u -d "@$at" +%FT%TZ 2>/dev/null || date -u -r "$at" +%FT%TZ)"
    return
  fi
  c="$(git commit-tree 'FETCH_HEAD^{tree}' -p FETCH_HEAD -m "keeper: heads $heads")" &&
    git push -q origin "$c:refs/heads/fleet-stop"
  echo "start: $why"
}
idle
```

- This turn is a doorbell, or its text says the wake was run by hand = go on
  with step 3, whatever it printed.
- `start: <why>`, an error, or nothing = go on with step 3.
- `quiet since <UTC>` = `gh api 'repos/<owner/repo>/issues?state=all&since=<UTC>&per_page=1'
  --jq length` (pull requests count; a number, never their text). `0` = report
  `idle: nothing moved since <UTC>`, end the turn. Any other answer, refused
  or erroring = go on with step 3.

Six hours after a run's end one starts anyway: clocked roles come due, and a
pause lifted in the environment moves no head. A wrong skip stops the fleet
unseen; a wrong start costs one short session. In doubt, start.
