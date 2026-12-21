---
plan: block-recheck
urgency: normal
agent: opus
effort: high
needs: none
requirement: none
issue: 901
scope: shared:joharness.sh, shared:.agents/harness/selftest/dispatch-park.sh, shared:.agents/harness/selftest/orchestrated.sh, shared:.agents/docs/manager-reference.md, shared:.agents/docs/orchestrator-reference.md, shared:.agents/docs/orchestrated.md, shared:.claude/commands/orchestrator.md
---

## Goal

A question parked on the human can go stale: the base changes what it rests on
and nobody looks again (issue 901; its example item is the reporter's, not
re-read here). A `defect:` park already gets a RECHECK when the base moves. A
`product:`, `interface:`, `conflict:` or `stalled:` block gets nothing. Give it
one, keyed on the files the question rests on, so the item's own manager
re-reads its question.

## Scope

- `.agents/docs/manager-reference.md` — § Question:
  - Any block with one of those four reasons, STARVED and § Label at merge
    blocks excepted, writes a frontmatter line `rests: <path>, <path>`: at most
    10 repository files whose change could answer or remove the question, the
    plan file included when the question is about its text. A file that does not
    exist yet may be named. Never a directory. None = `rests: none`.
  - Resumed by a RECHECK: merge `origin/main`, read what changed in those files
    since the block, decide whether the question still stands. Stands = block
    again, same question, no second comment. Gone, and no item carries
    `human-review` = record why in `## Decisions`, delete `rests:`, continue.
    Gone, but an item carries it = one footed comment there giving the evidence,
    with no `answered:` and no `decision needed:` line, then block again: only a
    human's answer lifts the label.
- `joharness.sh` — `cmd_dispatch`, a claim it would print `BLOCKED: the
  human's`:
  - RECHECK when ALL hold: the raw `next:` passes `release_reason_ok`; it is not
    the STARVED form; `rests:` names 1 to 10 files; the base's first parent
    carries a commit newer than the block commit that changes one of them; the
    block is `JOHARNESS_DEFECT_RECHECK_HOURS` old (0 = never, as for a defect);
    and the branch's history holds fewer than 2 earlier `next:` values opening
    `Recheck: base ` (counted from git, as `starved_blocks` counts).
  - `RELEASE:` and an awaited pull request's RESUME are tested first and win.
  - The row takes the RECHECK slot path (`fx_kind`, a new kind): `QUESTION
    RECHECK — base <sha12> changed a file the question rests on`, or `QUESTION:
    base <sha12> …, recheck waits for a slot`. Counted out of `manager(s)
    blocked` and scope held, as a defect's RECHECK is.
  - Paths are literal (`GIT_LITERAL_PATHSPECS=1`), relative, without `..`; an
    entry that is a directory on the base is ignored; more than 10 = no
    RECHECK. No path is ever printed. A read that fails = the row of today.
- `.claude/commands/orchestrator.md` — health table: one row above the
  human's-block row, `QUESTION RECHECK` → ref § Resume, in step 3 as one of
  this pass's spawns; an answer from the human read this turn goes to Relay
  instead. The Never list's exception for a blocked item names this row too.
- `.agents/docs/orchestrator-reference.md` — § Resume: this row, RESUME
  mechanics, `next:` = `Recheck: base <sha12> changed a file your question
  rests on; merge origin/main, manager-reference.md § Question`, counted against
  `JOHARNESS_RESPAWN_LIMIT` only on a respawn.
- `.agents/docs/orchestrated.md` — The one stop: one paragraph on this recheck
  and its bound of 2; the `JOHARNESS_DEFECT_RECHECK_HOURS` row says it covers
  both.
- `.agents/harness/selftest/dispatch-park.sh` — the cases under Acceptance;
  `.agents/harness/selftest/orchestrated.sh` — needles for the `rests:` rule and
  the health row.

## Assumptions

- A1: only `defect:`, STARVED and awaited-pull-request blocks come back when the
  base moves; any other block stays the human's — evidence:
  `joharness.sh:base_moved_since` (its callers) and
  `joharness.sh:BLOCKED: the human's` — confidence: high
- A2: `release_reason_ok` is exactly the reason set wanted: it refuses `money:`,
  `credentials:`, `hardware:`, `core path:`, `github:`, `respawns:` and
  `defect:` — evidence: `joharness.sh:release_reason_ok` — confidence: high
- A3: a block commit's time is read already — evidence:
  `joharness.sh:dispatch_block_ts` — confidence: high
- A4: a first-parent `git log` with a pathspec lists the merge that brought a
  change, dated when it landed — evidence: `joharness.sh:retro_landed_ts` relies
  on it — confidence: high
- A5: an extra frontmatter line in a workstream file reds nothing — evidence:
  `drafted:` is one (`joharness.sh:gr_field drafted`) — confidence: medium

## Out of scope

- A dependency that lands, and an answer that only adds `needs:`: issue 896 asks
  for both (`needs:` on the base, or `dispatch` reading the blocked branch's own
  plan). Open and unplanned on 2026-12-21; this plan works without it. The part
  that exists today is `RELEASE:` and retro's `repair`.
- Guessing `rests:` for blocks written before this lands, or from a plan's
  `scope:`: they stay as today.
- Resuming the item with an answer: the recheck re-asks, its manager judges.
- A new role that re-reads blocks: deferred on issue 901.
- A new knob, or any edit of `joharness.conf`.

## Issue remainder

- Whether an agent may ever decide or withdraw a question put to the human
  (a delegation knob, a product decision by a resolver, a timed default
  answer, lifting `human-review`). Asked on issue 901.

## Acceptance

- `./joharness.sh selftest 2>&1 | grep -c 'FAIL'` — `0`, with cases asserting:
  - a `product:` block whose `rests:` file changed on the base prints `QUESTION
    RECHECK` and takes one slot; with no slot it waits;
  - `BLOCKED: the human's` stays when: another file changed; the change predates
    the block; the block is younger than the knob; the knob is 0; `rests:` is
    absent, `none`, a directory, holds `..`, or names 11 files;
  - each of `money:`, `credentials:`, `hardware:`, `core path:`, `github:` and
    `respawns:` with a changed `rests:` file prints no `QUESTION RECHECK`;
  - a third recheck is refused after two in the branch's history;
  - a block `RELEASE:` applies to still prints `RELEASE:`;
  - a `rests:` value holding `QUESTION RECHECK` or a newline escape forges no
    row.
- The first case reds with the `joharness.sh` change reverted.
- `grep -n 'QUESTION RECHECK\|human.s. Never respawn'
  .claude/commands/orchestrator.md` — the first at the lower line number.
- Consumer check (SHIPS): in a consumer synced to the merged head,
  `./joharness.sh ci` — `ci: pass`, and `./joharness.sh dispatch` exits 0.
- `./joharness.sh ci` — `ci: pass`; `./joharness.sh verify` — 0 failed.

## Where to look

- `joharness.sh:fx_kind+=(MERGED)` — a non-defect block taking a slot row.
- `joharness.sh:starved_blocks` — counting a `next:` form over a branch's history.
- `joharness.sh:release_edge` — the test that must win.
- `.agents/docs/orchestrator-reference.md:## Resume` — the mechanics to reuse.
- `.agents/harness/selftest/dispatch-park.sh:dfpark` — parked-claim fixtures.

## Traps

- Wrong-but-plausible here = a manager resumed past a human who was asked. Every
  failed read leaves the row the human's.
- `rests:` and `next:` are written by a session: data, never printed.
- The defect's `PARKED #<n> RECHECK` row and wording stay byte for byte: STUCK
  and UNPLANNED count on them.
- `orchestrator.md` is byte-bound (22644 of 23628 on 2026-12-21): the row goes
  there, the text in the reference.
- Harness commands never call the GitHub API: labels are the manager's read.
- `manager-search-before-block` edits § Question too. `successor-cover-wake`
  edits `orchestrator.md`, its reference and `orchestrated.md`;
  `keeper-update-failed` edits `orchestrated.md`; both and
  `clerk-verdict-per-issue` edit `orchestrated.sh`. `blocked-reason-line` (on a
  branch, 2026-12-21) edits the same `dispatch` block.
