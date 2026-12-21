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
answer from a phone.

## Scope

- `.agents/docs/manager-reference.md` § Question — "Neither item exists":
  the manager opens ONE issue titled `question: <stem>` (search open issues
  for that title first; reuse it), writes `issue: <n>` in its workstream
  file, then runs steps 1 to 3 on it. A call fails = say so in `next:`, as
  today. After acting on the answer: release as written, then close it
  (`state_reason: completed`). Not for `core path: waiting on #<N>` (the
  item is that pull request) or `github:` (no GitHub to post to).
- `.agents/docs/orchestrator-reference.md` § Relay, the GitHub-answer
  paragraph — the `question:` issue the workstream file's `issue:` names is
  an open question to read, like the plan's `issue:`. Without this the
  answer is never read.
- `.agents/docs/orchestrated.md` — A human's answer, "Who acts": replace
  "neither exists = an orchestrator turn only" with the new rule.
- `.claude/commands/clerk.md` §2 — an issue titled `question:` that is
  listed under `claimed` or carries a footed `decision needed:` comment is
  never taken or decided, answered or not: its manager owns it. Skipped
  uncounted, named in the report.
- `joharness.sh` dispatch — a `BLOCKED: the human's` row whose workstream
  file has no `issue:`, whose `pr` is empty or `none`, and whose `next:`
  opens `product:`, `interface:`, `money:`, `credentials:`, `hardware:`,
  `conflict:` or `core path:` (without `waiting on #`) also prints
  `UNASKED: no GitHub item carries this question — ask it to post
  manager-reference.md § Question, order nothing`. Not on a `STARVED
  UNASKED` or `INVALID BLOCK?` row. `stalled:` and `respawns:` never print
  it: the orchestrator writes those.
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
- Selftests — a dispatch case for `UNASKED` (printed; absent with `issue:`,
  with a pull request, on `core path: waiting on #`); needles for the
  manager-reference, Relay and clerk rules.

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

- `grep -c 'question: <stem>' .agents/docs/manager-reference.md` — 1 or more.
- `grep -c 'titled `question:`' .claude/commands/clerk.md` — 1 or more (0
  today).
- The new dispatch case and needles fail on the unchanged files and pass
  after the edit.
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
  2026-12-21 against the passing size: `manager.md` 10274 of 10279,
  `clerk.md` 15773 of 15856, `orchestrator.md` 22644 of 23628. Trim first;
  raise a bound only with the reason in its comment.
- `answered-block-wakes` edits the same manager docs, `joharness.sh` and
  `orchestrator.md`; `stop-and-limit-recovery` and `successor-cover-wake`
  edit the orchestrator docs; `clerk-verdict-per-issue` edits `clerk.md`.
