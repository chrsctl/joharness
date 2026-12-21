---
plan: answered-block-wakes
urgency: normal
agent: opus
effort: high
needs: none
requirement: none
issue: 896
scope: shared:.claude/commands/manager.md, shared:.agents/docs/manager-reference.md, shared:.claude/commands/orchestrator.md, shared:.agents/docs/orchestrator-reference.md, shared:.agents/docs/orchestrated.md, shared:.agents/harness/selftest/orchestrated.sh, shared:.agents/harness/selftest/reading-budget.sh
---

## Goal

Answered or stuck items never resume (issue 896): an answer of "after those
plans" stays on the blocked branch, reports go to a retired orchestrator, and
a session waits on a permission prompt nobody sees.

## Scope

- `.agents/docs/manager-reference.md` § Question, "Resumed on an answer" —
  an answer that only orders the item after other plans: first push the
  workstream file `status: blocked`, `next:` = the reason word of the
  original block, then the awaited plan stems, each whole; then land the
  wider `needs:` on the base as your own plan-only pull request (step 7
  whole), and exit. The edge is newer than the block, so dispatch prints
  `RELEASE:` (`joharness.sh:release_edge`). Never leave `needs:` on the
  blocked branch only. A block reason `release_reason_ok` refuses
  (`money:`, `credentials:`, `hardware:`, `core path:`, `github:`,
  `respawns:`, `defect:`) stays as it is today.
- `.agents/docs/manager-reference.md` — a command a permission check or
  classifier refuses, or that would open an approval prompt: take the
  non-destructive route the tool output names; none = `status: blocked`,
  push. Never end a turn waiting on an approval. One pointer in
  `.claude/commands/manager.md` §3.
- `.claude/commands/orchestrator.md` §3, the lead line — the manager
  addresses the live session titled `🎼 orchestrator: <owner/repo>` (resolve
  it by title with its transport; none, or several = the id in the prompt).
  § Create session in the reference says the same.
- `.claude/commands/orchestrator.md` §2 — a health row, ahead of the
  `STALL?` rows: a manager waiting on a permission prompt past the stall
  window = one `PushNotification` with the pending command and the session
  link, ledger `notified=<stem>`; no nudge, no kill.
- `.agents/docs/orchestrated.md` — record the three rules.
- `.agents/harness/selftest/orchestrated.sh` — a needle per rule.

## Assumptions

- A1: `release_edge` needs the edge on the base queue and the stem named in
  `next:`, newer than the block — evidence: `joharness.sh:release_edge` —
  confidence: high
- A2: `get_session` shows that a session waits on a permission prompt
  (`status_bucket` BLOCKED with a `status_detail`) — evidence:
  `.agents/docs/orchestrator-reference.md:## Control plane fields` —
  confidence: low (check on a real session first; refuted = write no health
  row, say so in the pull request body, the classifier rule stands)

## Out of scope

- A `WAITS ON:` line read from the blocked branch's own `needs:`.
- A retired orchestrator forwarding messages.
- Changing `release_reason_ok`.

## Acceptance

- `grep -c 'approval prompt' .agents/docs/manager-reference.md` — 1 or more.
- `grep -c 'permission prompt' .claude/commands/orchestrator.md` — 1 or more,
  or the pull request body states A2 was refuted.
- The new selftest needles fail on the unchanged files and pass after the
  edit.
- Consumer check (SHIPS): in a consumer synced to the merged head,
  `./joharness.sh ci` — `ci: pass`, and `grep -c 'approval prompt'
  .agents/docs/manager-reference.md` — 1 or more.
- `./joharness.sh ci` — `ci: pass`; `./joharness.sh verify` — 0 failed.

## Where to look

- `.agents/docs/manager-reference.md:## Question` — the resume paragraph.
- `joharness.sh:release_reason_ok` — which blocks a queue edge releases.
- `.claude/commands/orchestrator.md:Learned something about an item` — the
  lead line.

## Traps

- Byte bounds (`.agents/harness/selftest/reading-budget.sh`): trim to fit.
- `blocked-question-has-an-item` edits § Question too;
  `stop-and-limit-recovery` edits the same health table;
  `successor-cover-wake` edits the orchestrator docs.
