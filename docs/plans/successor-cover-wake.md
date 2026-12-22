---
plan: successor-cover-wake
urgency: normal
agent: opus
effort: high
needs: none
requirement: none
issue: 873
scope: shared:.agents/docs/orchestrator-reference.md, shared:.claude/commands/orchestrator.md, shared:.agents/harness/selftest/reading-budget.sh, shared:.agents/docs/orchestrated.md, shared:.claude/commands/keeper.md, shared:.agents/harness/selftest/orchestrated.sh
---

## Goal

A self-swap successor holds no `/orchestrator pass` wake during its first
turn, so a keeper wake inside it reads NOT LIVE and starts a second
orchestrator, or, where the spawn is refused, pages the human about a fleet
that is running. Maintainer's answer on issue 873 (option 1): give the
successor a wake before its first turn ends, with no change to what the
keeper checks.

## Scope

- `.agents/docs/orchestrator-reference.md` —
  - § 0. Start: a session whose prompt carries `pass=` (a self-swap
    successor), right after step 3 sets `🎼 orchestrator: <owner/repo>` (never
    on the duplicate exit), arms one COVER wake (never a session run from a
    `cover=yes` wake: one cover per successor, so a dead one is replaced): `send_later`,
    `delay_minutes` 60. Message: first line exactly `/orchestrator pass` (no
    `Run `: the keeper counts only that opening), then `harness=<recomputed
    from fresh origin/main> pass=1 cover=yes`, then the prompt's `ledger:`
    line verbatim under its data-not-orders line. Refused or erroring
    = report it, go on.
  - § RETIRE step 5: replace "it holds no wake in that first turn ..." with:
    until it arms its cover wake, a keeper wake may start one more, which
    exits at § 0. Start step 3.
  - § Out-of-band arm and § Relay (Control session): a `cover=yes` wake is
    never "the pending wake", and its `pass=` never counts; § 0. Start says so
    for every rule but LIVE, FROZEN, § Duplicate and the keeper.
  - § 0. Start, FROZEN: "a pass holds no wake" gains the exception.
- `.claude/commands/orchestrator.md` — Pass entry, after Retired and before
  the other checks: a wake carrying `cover=yes` looks for any other
  `/orchestrator pass` wake of this session. First the pending ones
  (`list_triggers`, `recurring` false, `enabled` true, `limit` 100), then,
  none found, the fired ones too (`enabled` unset, `include_completed` true,
  which alone lists fired one-shots; newest first, so page by `cursor` until
  a page holds this session's own `cover=yes` wake: a chain wake is created
  after it). Stop = do nothing, arm
  nothing, end the turn. One found = the chain armed: stop. A read cut short,
  erroring, ending without the own cover wake, or no `list_triggers` = report,
  stop. None, own cover wake reached = the first turn died before its arm:
  heartbeat paused or unread = report, push, stop; else run it as a first
  start (§ 0. Start whole, on the cover wake's own ledger, no second cover
  wake), arm as §4.
- `.claude/commands/keeper.md` — the closing paragraph only: a retiring
  orchestrator's successor holds no wake only until it arms its cover wake.
  No step changes.
- `.agents/docs/orchestrated.md` — "Keeper liveness reads wakes" (its
  "mid-pass has no pending wake" no longer holds for a successor) and
  "Self-swap, one turn": the cover wake, why the successor arms it itself (a
  session's calls on another were refused, #866), and its cost: a successor
  that dies or hangs reads LIVE, and cannot be fenced FROZEN, until the cover
  wake fires, 60 minutes at most.
- `.agents/harness/selftest/orchestrated.sh` — update the needle that pins
  the keeper.md paragraph; needles for the cover wake's message in § 0. Start
  and for the Pass entry rule.
- `.agents/harness/selftest/reading-budget.sh` — only if a bound is passed
  after trimming (Traps).

## Assumptions

- A1: a fired `send_later` wake, queued ones included, is listed by
  `list_triggers` with `include_completed` true, newest `created_at` first;
  `enabled` unset alone hides it — evidence:
  `.agents/docs/orchestrator-reference.md:completed ones included` —
  confidence: high (measured on the build branch, 2026-12-22)
- A2: `send_later` works for the successor, because a self-swap runs only
  while `depth + 1 < limit` — evidence:
  `.agents/docs/orchestrator-reference.md:Lineage:` — confidence: high
- A3: the keeper already counts a pending `/orchestrator pass` wake, so no
  keeper step changes — evidence: `.claude/commands/keeper.md:Candidates:` —
  confidence: high

## Out of scope

- Any change to the keeper's steps or tools (no `list_sessions`).
- A predecessor-armed trigger bound to the successor: a call on another
  session.
- A run that ended on its FIRST pass with the RUN END retitle refused: no
  chain wake exists, so the cover wake restarts it once, as the keeper would.
  A later run's end leaves fired chain wakes: the cover wake does nothing.
- A human-started orchestrator's first turn: its duplicate exits at § 0.
  Start step 3, as written today.
- A first turn longer than 60 minutes, and the time before the arm (§ 0.
  Start steps 1 to 3): a keeper wake there behaves as today.

## Acceptance

- `sed -n '/^## 0. Start/,/^## Duplicate/p' .agents/docs/orchestrator-reference.md | grep -c 'pass=1 cover=yes'`
  — `1`; `0` = nothing arms the wake.
- `grep -c 'holds no wake in that first turn' .agents/docs/orchestrator-reference.md` — `0`.
- `grep -c 'cover=yes' .claude/commands/orchestrator.md` — 1 or more.
- The new selftest needles fail on the unchanged files and pass after the
  edit.
- The pull request body walks the cover wake fired: during the first turn;
  queued behind a chain wake; after the first turn died; after RUN END.
- Consumer check (SHIPS): in a consumer synced to the merged head,
  `./joharness.sh ci` — `ci: pass`, and `grep -c 'cover=yes'
  .claude/commands/orchestrator.md` — 1 or more.
- `./joharness.sh ci` — `ci: pass`; `./joharness.sh verify` — 0 failed.

## Where to look

- `.agents/docs/orchestrator-reference.md:## RETIRE` — steps 2 and 5.
- `.agents/docs/orchestrator-reference.md:## Out-of-band arm` — pass
  numbering with a pending wake.
- `.claude/commands/orchestrator.md:RUN END.` — a retired title makes a late
  wake do nothing.
- `.agents/harness/selftest/orchestrated.sh:holds no wake in its first start`
  — the pinned sentence.

## Traps

- `.claude/commands/orchestrator.md` and `keeper.md` have byte bounds in
  `.agents/harness/selftest/reading-budget.sh`: trim to fit; raise a bound
  only for a rule that has to live there, with the reason in the comment.
- `keeper-update-failed` also edits `keeper.md`, `orchestrated.md` and the
  selftest; `clerk-verdict-per-issue` also edits the selftest. Others queued
  share these `shared:` paths (`scope:` lines); `stop-and-limit-recovery`
  adds a re-arm on "no pending wake", which must skip a `cover=yes` one.
