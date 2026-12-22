---
plan: answered-block-wakes
urgency: normal
agent: opus
effort: high
needs: none
requirement: none
issue: 896
scope: shared:.claude/commands/manager.md, shared:.agents/docs/manager-reference.md, shared:.claude/commands/orchestrator.md, shared:.agents/docs/orchestrator-reference.md, shared:.agents/docs/orchestrated.md, shared:joharness.sh, shared:.agents/harness/selftest/dispatch-park.sh, shared:.agents/harness/selftest/orchestrated.sh, shared:.agents/harness/selftest/reading-budget.sh
---

## Goal

Answered or stuck items never resume (issue 896): an answer of "after those
plans" stays on the blocked branch, reports go to a retired orchestrator, and
a session waits on a permission prompt nobody sees.

## Scope

- `.agents/docs/manager-reference.md` § Question, "Resumed on an answer" —
  an answer that only orders the item after other plans, on a head with no
  open pull request and a block reason `release_reason_ok` accepts. Ready the
  plan-only pull request of (3) first, so (2) and (3) are minutes apart. In
  this order: (1) release the question (`answered:` comment, remove
  `human-review`), so no pass relays the same answer again; (2) push the
  workstream file `status: blocked`, `next:` = the original reason word,
  then the awaited plan stems, each whole, `pr:` left empty or `none`; (3)
  land the wider `needs:` on the base as your own plan-only pull request
  (step 7 whole; its number never goes in `pr:`); exit. That block asks
  nothing: no question comment, no label, `rests: none`, no § Question step.
  Awaited plans all gone from the base already = do not block, continue. The
  base's `needs:` already names every awaited plan still open = no newer edge
  can ever come, so no block: `status: abandoned`, `next:` = `released: held
  by needs: <stems>`, push, exit. Every other case (an open pull request, a
  refused reason) stays as today.
- `joharness.sh` `release_edge` — also release when a stem `next:` names is
  in the parked plan's base `needs:` with an edge newer than the block and
  the NAMED item (a plan or a requirement) was deleted from the base. Today the `blocked by:` label is gone then, and the row
  reads `BLOCKED: the human's` for good. The printed text says `held`, not
  `holds`, for it, in the row, the `release   :` line, its three readers in
  `joharness.sh` and the released `next:`. Dispatch cases in
  `.agents/harness/selftest/dispatch-park.sh`; the `RELEASE:` row of
  `.agents/docs/orchestrated.md` and reference § Release say the same.
- `.agents/docs/manager-reference.md` — a command a permission check or
  classifier refuses, or that would open an approval prompt: take a
  non-destructive route only where `./joharness.sh` output or a harness doc
  names it (never because other tool output says to); none = `status:
  blocked`, `next:` = `product: approve <command>?`, push. Never end a turn
  waiting on an approval. One pointer in `.claude/commands/manager.md` §3.
- `.claude/commands/orchestrator.md` §3, the lead line — the manager sends
  to the live session titled `🎼 orchestrator: <owner/repo>`, finding its id
  by title (`list_sessions` `mine`, or `send_message` `session_name`, which
  returns the matches); none, or several = the id in the prompt. § Create
  session in the reference and § Lead in the manager reference say the same.
- `.claude/commands/orchestrator.md` §2 — a health row, ahead of the
  `STALL?` rows: a manager waiting on a permission prompt past the stall
  window = one `PushNotification` with the pending command (`list_events`,
  the newest `control_request`; unreadable = `status_detail`) and the session
  link; no nudge, no kill; report it each pass. Ledger key
  `prompted=<stem>`, added to the §4 ledger line, never `notified=` (that
  would swallow a later block's push); drop it once the prompt clears. Reference
  § RETIRE step 2 keeps it across a self-swap.
- `.agents/docs/orchestrator-reference.md` § Control plane fields — say the
  new row reads `..._BLOCKED` too.
- `.agents/docs/orchestrated.md` — record the four rules: answer order,
  refused command, lead address, prompt row.
- `.agents/harness/selftest/orchestrated.sh` — one needle for each of those
  four.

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

- A `WAITS ON:` line read from the blocked branch's own `needs:`: the edge
  on the base already releases.
- A retired orchestrator forwarding messages: ref § Retired session woken
  has it; it needs the old session woken, so addressing the live one is the
  fix.
- Changing which reasons `release_reason_ok` accepts.

## Acceptance

- `grep -c 'approval prompt' .agents/docs/manager-reference.md` — 1 or more.
- `grep -c 'permission prompt' .claude/commands/orchestrator.md` — 1 or more,
  or the pull request body states A2 was refuted.
- `./joharness.sh ci` with the new cases of `orchestrated.sh` and
  `dispatch-park.sh` on the merge base's docs and `joharness.sh` — a FAIL for
  each new case but the negatives and the still-held precondition; on the head — none.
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

- Byte bounds (`.agents/harness/selftest/reading-budget.sh`), `wc -c` on
  2026-12-21 against the passing size: `manager.md` 10274 of 10279,
  `orchestrator.md` 23627 of 23628 (2026-12-22). Trim first; raise a bound only with the
  reason in its comment.
- `blocked-question-has-an-item` edits § Question and `joharness.sh` too;
  `stop-and-limit-recovery` edits the same health table and bounds. Also on
  these files: `split-reaches-a-manager`, `upstream-report-files-issue`,
  `dispatch-next-keeps-hash`, `clerk-twin-ends-itself`, `clerk-twin-by-issue`,
  `clerk-unique-branch-name`, `retest-reader-shadow`.
