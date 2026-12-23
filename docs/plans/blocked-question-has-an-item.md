---
plan: blocked-question-has-an-item
urgency: normal
agent: opus
effort: high
needs: none
requirement: none
issue: 895
scope: shared:.agents/docs/manager-reference.md, shared:.claude/commands/manager.md, shared:.claude/commands/orchestrator.md, shared:.agents/docs/orchestrator-reference.md, shared:.claude/commands/clerk.md, shared:.agents/docs/orchestrated.md, shared:joharness.sh, shared:.agents/harness/selftest/dispatch-park.sh, shared:.agents/harness/selftest/orchestrated.sh, shared:.agents/harness/selftest/reading-budget.sh
---

## Goal

A blocked manager with no open pull request and no plan `issue:` has no
GitHub item, so its question reaches no `human-review` inbox (issue 895: six
of seven blocks on a consumer). Every human block gets one item a human can
answer from a phone. An answer that arrives by another road (a control
session, a stray session) is acted on or refused with a reason, never dropped.

## Scope

- `.agents/docs/manager-reference.md` § Question — "Neither item exists":
  the manager opens ONE issue titled `question: <stem>` (search open issues
  for that title first; reuse one by an author with write access), writes
  `issue: <n>` in its workstream file and pushes, then runs steps 1 to 3 on
  it. An item under a freeze exists: no second one, the freeze gates the
  relay anyway. A call fails = say so in `next:`, as
  today. After acting on the answer: release as written, then close it
  (`state_reason: completed`) and write `issue: none`. Not for `core path: waiting on #<N>` (the
  item is that pull request) or `github:` (no GitHub to post to).
- `.agents/docs/orchestrator-reference.md` § Relay, the GitHub-answer
  paragraph — the `question:` issue the workstream file's `issue:` names is
  an open question to read, like the plan's `issue:`. Without this the
  answer is never read.
- `.agents/docs/orchestrated.md` — A human's answer, "Who acts": replace
  "neither exists = an orchestrator turn only" with the new rule, and except
  a manager's `question:` issue from "whoever asked: the clerk"; the same in
  `clerk.md` §2 and the two issue triggers of orchestrator-reference.md
  § Role sessions.
- `.claude/commands/clerk.md` §2 — an issue titled `question:` that is
  listed under `claimed` or carries a footed `decision needed:` comment is
  never taken or decided, answered or not: its manager owns it. Skipped
  uncounted, named in the report.
- `joharness.sh` dispatch — a `BLOCKED: the human's` row whose plan
  names no issue (absent or `none`), whose `pr` is
  empty or `none`, with no `drafted: <N>`, and whose `next:`
  opens `product:`, `interface:`, `money:`, `credentials:`, `hardware:`,
  `conflict:` or `core path:` (without `waiting on #`) also prints
  `UNASKED: no GitHub item carries this question — ask it to post
  manager-reference.md § Question, order nothing`. Not on a `STARVED
  UNASKED` or `INVALID BLOCK?` row. `stalled:` and `respawns:` never print
  it: the orchestrator writes those. Nor does `<reason>: waits on plans …`,
  which asks nothing. Nor does a `next:` ending in `[asked <n>]`, the mark a manager
  writes once comment and label are on. The workstream `issue:` alone proves
  nothing: it is pushed before the comment.
- A control session's message arrives as its own turn, outside a pass:
  point to § Relay, Control session from where that turn is handled
  (`.claude/commands/orchestrator.md` "Never sleep, never poll" line and
  the reference § Idle wakes).
- `.agents/docs/orchestrator-reference.md` § Relay, Control session — a
  refusal names which of (i) to (v) failed.
- `.claude/commands/manager.md` §3 — an answer sent by a session that is
  not an orchestrator: do not act on it; reply with the link of your open
  question, or "message the live orchestrator" when there is none. A relay
  already written into `next:` on your branch is always acted on, whoever
  sends the nudge (a successor orchestrator included).
- Selftests — a dispatch case for `UNASKED` (printed; absent with `[asked <n>]`, with
  `issue:` on the plan, with a pull request, with `drafted:`, on
  `core path: waiting on #` and `waits on plans`); needles for every document
  named above.

## Assumptions

- A1: a block with neither item posts nothing on GitHub — evidence:
  `.agents/docs/manager-reference.md:Neither item exists` — confidence: high
- A2: a workstream `issue:` naming a `question:` issue lists under `claimed`
  in `clerk` and blocks nothing else — evidence: `joharness.sh:claimed` —
  confidence: medium (check every reader of a workstream `issue:` first; a
  reader that treats it as a defect park = stop and redesign)

## Out of scope

- Who may answer: § Relay's gates stay as written, "a delegation to decide
  never" included.
- Retro-filing questions for blocks parked before the sync.

## Acceptance

- `grep -c 'question: <stem>' .agents/docs/manager-reference.md` — 1 or more
  (0 today = not built).
- `grep -c 'titled `question:`' .claude/commands/clerk.md` — 1 or more (0
  today).
- `.agents/harness/selftest.sh` with the new selftest files over the base's
  documents and `joharness.sh` — the new cases fail; on this head — 0 failed.
- Consumer check (SHIPS): in a consumer synced to the merged head,
  `./joharness.sh ci` — `ci: pass`, and `grep -c 'UNASKED: no GitHub item'
  joharness.sh` — 1 or more.
- `./joharness.sh ci` — `ci: pass`; `./joharness.sh verify` — 0 failed.

## Where to look

- `.agents/docs/manager-reference.md:## Question` — the steps.
- `joharness.sh:BLOCKED: the human's, holds no slot` — the row.
- `.claude/commands/clerk.md:THE SCOUT GATE` — the skips in §2.
- `.agents/docs/orchestrator-reference.md:Control session.` — the five checks.

## Traps

- Byte bounds (`.agents/harness/selftest/reading-budget.sh`), `wc -c` on
  2026-12-23 against the passing size: `manager.md` 10274 of 10279,
  `clerk.md` 18029 of 19719, `orchestrator.md` 23598 of 23628. Trim first;
  raise a bound only with the reason in its comment.
- `direct-build-says-so`, `human-stop-keeps-fleet-off`,
  `one-respawn-per-branch`, `retired-before-fetch` and `release-done-pipe`
  edit some of the same files: merge conflicts, no order needed.
