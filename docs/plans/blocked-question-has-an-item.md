---
plan: blocked-question-has-an-item
urgency: normal
agent: opus
effort: high
needs: none
requirement: none
issue: 895
scope: .agents/docs/manager-reference.md, shared:.claude/commands/manager.md, shared:.claude/commands/orchestrator.md, shared:.agents/docs/orchestrator-reference.md, shared:.claude/commands/clerk.md, shared:.agents/docs/orchestrated.md, shared:joharness.sh, shared:.agents/harness/selftest/dispatch-park.sh, shared:.agents/harness/selftest/orchestrated.sh, shared:.agents/harness/selftest/reading-budget.sh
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
  (`state_reason: completed`). The same replaces "Neither item exists" for a
  manager whose plan has `issue: none`.
- `.claude/commands/clerk.md` §2 — an issue titled `question:` is never
  taken, never decided, answered or not: the blocked manager owns it. Skipped
  uncounted.
- `joharness.sh` dispatch — a `BLOCKED: the human's` row whose workstream
  file has no `issue:` and whose `pr` is empty or `none` also prints
  `UNASKED: no GitHub item carries this question`. Not on a row already
  printing `STARVED UNASKED`.
- `.claude/commands/orchestrator.md` §2, human-block row — a control
  session's message is read by ref § Relay, Control session; one pointer.
- `.agents/docs/orchestrator-reference.md` § Relay, Control session — a
  refusal names which of (i) to (v) failed.
- `.claude/commands/manager.md` §3 — an answer from any session but your
  orchestrator: do not act; reply with the link of your open question, or
  "message the live orchestrator" when there is none.
- `.agents/docs/orchestrated.md` — A human's answer: name the `question:`
  issue.
- Selftests — a dispatch case for `UNASKED` (printed, and absent with
  `issue:` or a pull request); needles for the manager-reference and clerk
  rules.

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
- `grep -c 'question:' .claude/commands/clerk.md` — 1 or more.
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

- Byte bounds (`.agents/harness/selftest/reading-budget.sh`): trim to fit.
- `answered-block-wakes` edits the same manager docs, `joharness.sh` and
  `orchestrator.md`; `stop-and-limit-recovery` and `successor-cover-wake`
  edit the orchestrator docs; `clerk-verdict-per-issue` edits `clerk.md`.
