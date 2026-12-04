---
plan: frozen-orchestrator-fence
urgency: normal
agent: opus
effort: high
needs: none
requirement: none
serves: all
issue: none
scope: .agents/docs/orchestrator-reference.md, .claude/commands/keeper.md, shared:.agents/docs/orchestrated.md, shared:.agents/harness/selftest/orchestrated.sh
---

## Goal

`orchestrated.md` (Heartbeat) lists an unresolved failure: "A frozen
orchestrator still reading `RUNNING` makes every started orchestrator exit
at step 0's one-orchestrator check." A session stuck in one turn stays
`RUNNING` forever, so the fleet stops until a human notices. Gas City
solves the same case with an incarnation fence: a successor marks the old
incarnation dead, and an old process can no longer act as the live one.
joharness already has that fence, the title: a `💤 orchestrator (retired)`
title is never LIVE and its next wake does nothing. What is missing is a
rule that tells a live orchestrator from a frozen one. After this plan an
orchestrator that is `RUNNING` with no event for longer than
`JOHARNESS_STALL_MINUTES` and holds no pending `/orchestrator pass` wake is
FROZEN: never LIVE. The keeper starts a new one, and the new one interrupts
the frozen one, retitles it retired and proceeds.

## Scope

- `.agents/docs/orchestrator-reference.md`, `## 0. Start` step 3 — define
  FROZEN beside LIVE: titled `🎼 orchestrator: <owner/repo>`,
  `session_status` `RUNNING`, `updated_at` older than
  `JOHARNESS_STALL_MINUTES` (the value `./joharness.sh conf` prints) from
  now (`date -u`), and no pending `/orchestrator pass` wake bound to it. A
  FROZEN session is not LIVE. The fence takes the place of today's
  "another LIVE one with an earlier `created_at`" check, before the own
  `🎼` retitle: older sessions LIVE by today's definition, any one not
  FROZEN = today's exit, fence nothing; all of them FROZEN (one or more) =
  the new orchestrator fences each, oldest first, in this order: `interrupt_session` it; `set_session_title` it
  `💤 orchestrator (retired): <owner/repo>`; report `fenced frozen <id>:
  updated_at <t>`; `PushNotification` once with the same text (absent =
  reported only); then proceeds as the one orchestrator. Either call
  refused or erroring = report it verbatim, do NOT proceed, run today's
  "another LIVE one" branch whole (step 5 report-only, the `👯` duplicate
  retitle as its last act) (two live orchestrators are worse
  than none for an hour). This refusal rule is the fence's own: § Optional
  tools' `interrupt_session` and `set_session_title` rows do not apply to it.
- `.claude/commands/keeper.md` step 2 — the "Each counts when ... `RUNNING`
  or `PENDING`" clause (last-started id, `parent_session_id`; trigger
  candidates hold a wake, so never meet FROZEN): one that reads `RUNNING`
  but meets FROZEN (same definition, refer to `orchestrator-reference.md`
  "## 0. Start" step 3 by name rather than restating it) is NOT LIVE. The
  pinned sentence "Neither, and no pending wake = NOT LIVE, whatever its
  title." stays verbatim. The closing "An orchestrator a human started"
  paragraph gains that a FROZEN one is fenced, not exited on. The keeper
  itself never interrupts or retitles it ("Never nudge or archive an
  orchestrator from here" stays): the orchestrator it starts does. Must fit
  `keeper.md`'s reading budget: bound 7643 bytes (`reading-budget.sh`,
  counted 6949 + 10%); today 6949.
- `.agents/docs/orchestrated.md`, Heartbeat, the bullet "A frozen
  orchestrator still reading `RUNNING`" — replace "Unresolved." with one
  sentence naming the FROZEN rule and where it lives. Same file, the keeper
  paragraph's pinned "or a `RUNNING` or `PENDING` orchestrator it started
  itself or that started it" stays verbatim and gains a FROZEN exclusion
  right after it.
- `.agents/harness/selftest/orchestrated.sh` — add needles (`expect` /
  `refute` grep one fixed string): against the folded reference
  (`reffold`), step 3's FROZEN definition and `fenced frozen`; against
  folded `keeper.md`, its FROZEN clause; against folded `orchestrated.md`
  (`orcdocfold`), `refute` the string `one-orchestrator check. Unresolved.`
  and `expect` the new FROZEN sentence.

## Assumptions

- A1: step 3 makes a newer orchestrator exit whenever an older session titled orchestrator is `RUNNING`, with no freshness test — evidence: `.agents/docs/orchestrator-reference.md:One orchestrator per repo` — confidence: high
- A2: a retired title is never LIVE and its next wake does nothing — evidence: `.claude/commands/keeper.md:SWAP — the one place`, `.claude/commands/orchestrator.md:Retired` — confidence: high
- A3: a working pass emits events well inside 45 minutes, so `updated_at` older than `JOHARNESS_STALL_MINUTES` while `RUNNING` is not a slow pass — evidence: `.agents/docs/orchestrated.md:JOHARNESS_HEALTH_MINUTES` (10-minute cadence), `.agents/docs/orchestrated.md:JOHARNESS_ORCHESTRATOR_PASSES` (~23k tokens a pass) — confidence: medium; the manager confirms against one orchestrator transcript (`list_events`) before building
- A4: `interrupt_session` stops a turn at its next checkpoint, so a frozen session that is merely slow cannot keep spawning after the fence — evidence: tool description of `interrupt_session` — confidence: medium

## Out of scope

- A new knob. `JOHARNESS_STALL_MINUTES` already means "no sign of life this
  long"; knobs are the human's.
- The keeper interrupting, archiving or retitling anything.
- Fencing managers: their stall path (NUDGE, KILL) exists.
- Any change to `.claude/commands/orchestrator.md`: step 3 lives in the
  reference, which it already points at (budget: 18 bytes left).

## Acceptance

- `git grep -c FROZEN -- .agents/docs/orchestrator-reference.md .claude/commands/keeper.md` — both files listed with 1 or more.
- `git grep -n -A1 'A frozen orchestrator still reading' -- .agents/docs/orchestrated.md | grep -c Unresolved` — prints `0`, while `git grep -c 'A frozen orchestrator still reading' -- .agents/docs/orchestrated.md` prints `.agents/docs/orchestrated.md:1` (the bullet kept, not reworded away).
- `wc -c < .claude/commands/keeper.md` — at most 7643.
- `.agents/harness/selftest.sh` — 0 failed; `grep -c 'fenced frozen' .agents/harness/selftest/orchestrated.sh` prints 1 or more; reverting the reference's step 3 edit alone turns it red.
- `./joharness.sh ci` — `ci: pass`.
- SHIPS: these docs sync; in a consumer `git grep -c FROZEN .claude/commands/keeper.md` after sync prints 1 or more.

## Where to look

- `.agents/docs/orchestrator-reference.md:## 0. Start` — step 3.
- `.claude/commands/keeper.md:LIVE` — step 2's definition.
- `.agents/docs/orchestrated.md:A frozen orchestrator still reading` — the open item.
- `.agents/docs/orchestrator-reference.md:## Control plane fields` — `updated_at` decides nothing ALONE: FROZEN pairs it with the missing wake and `RUNNING`.
- `.agents/harness/selftest/orchestrated.sh` — existing needles to copy.

## Traps

- Two live orchestrators double-spawn managers: when in doubt the new one
  exits, as today.
- `updated_at` alone decides nothing (Control plane fields): FROZEN needs
  all three signals.
- Never raise a reading-budget bound to fit the text.
- `.agents/harness/` names no specific environment.
- Shared files (`orchestrated.md`, `selftest/orchestrated.sh`): merge
  `origin/main` in, never rebase; add needles, never edit existing ones.
