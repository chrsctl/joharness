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
and nobody looks again (issue 901). A `defect:` park already gets a RECHECK when
the base moves; a `product:` or `interface:` block gets nothing. Give those two
one, keyed on the files the question rests on, so the item's own manager
re-reads its question. Baseline, the requester's measurement of one consumer,
2026-11-30 to 2026-12-21, not re-taken here: 17 `product:` blocks, 605 hours
parked, about 308 without an outage. `defect:` (median 1.4 h) and `conflict:`
(median 0.7 h) blocks already resume well and stay as they are.
What it gains: a question already posted under `human-review` still waits for
the human, who now finds the evidence beside it. Only a block no item carries
that label for continues by itself, and `blocked-question-has-an-item` (issue
895) makes those rare. So the measure is the human's time to answer, not blocks
that vanish.

## Scope

- `.agents/docs/manager-reference.md` — § Question:
  - A `product:` or `interface:` block, a § Label at merge block excepted,
    writes a frontmatter line `rests: <path>, <path>`: at most
    10 repository files whose change could answer or remove the question, the
    plan file included when the question is about its text. A file that does not
    exist yet may be named. Never a directory. None = `rests: none`.
  - Every resume, whatever woke it (Relay, Resume, RECHECK), deletes the
    `rests:` line in its first commit; a new block writes its own.
  - Resumed by a RECHECK: the question is the `next:` of the parent of the
    commit that wrote `Recheck: base ` (`git show <commit>^:<file>`), as a
    relay's is; merge `origin/main`, read what that merge changed in
    those files (what the branch lacked, whatever its date), decide whether the
    question still stands. Stands = block again, same question, its own
    `rests:`, no second comment. Gone, and no item carries `human-review` =
    record why in `## Decisions`, continue. Gone, but an item carries your own
    open question = one footed comment there giving the evidence, with no `answered:` and no `decision needed:` line, then block
    again: only a human's answer lifts the label. An item under a freeze, or
    another's question = no comment, block again.
- `joharness.sh` — `cmd_dispatch`, a claim it would print `BLOCKED: the
  human's`:
  - RECHECK when ALL hold, `next:` read raw with a leading quote stripped once,
    before every test:
    - it opens `product:` or `interface:`, and not `product: human-review label
      on PR` (§ Label at merge's own text: a human's freeze, whatever `rests:`
      says);
    - `rests:` names 1 to 10 files;
    - the base's first parent carries a commit the branch head does not contain
      that changes one of them (reachability, not time: a change that landed just
      before the block, unseen by the manager, counts). Walk it without a
      pathspec, `--first-parent --diff-merges=first-parent --name-only <base>
      ^<branch head>`, and match the paths afterwards: with `-- <path>` git
      drops the first merge after the branch point, silently, when the branch's
      tip is the newer. With
      `--no-renames` (else a moved file prints its new name only) and
      `core.quotePath=false`. No merge base with the branch, or a shallow root
      (`shallow_roots_file`: git diffs it against the empty tree) in the walk
      = a failed read, no RECHECK;
    - the block is `JOHARNESS_DEFECT_RECHECK_HOURS` old (0 = never, as for a
      defect);
    - the branch's history holds fewer than 2 earlier `next:` values opening
      `Recheck: base ` (counted from git, as `starved_blocks` counts). Per
      branch, on purpose, whichever question it was: the bound on cost.
  - `RELEASE:` and an awaited pull request's RESUME are tested first and win.
  - The row takes the RECHECK slot path (`fx_kind`, a new kind): `QUESTION
    RECHECK — base <sha12> changed a file the question rests on`, or `QUESTION:
    base <sha12> …, recheck waits for a slot`. Counted out of `manager(s)
    blocked` and scope held, as a defect's RECHECK is; ranked and labelled
    `RECHECK` on the slots and verdict lines with it. Never counted toward the
    red-base hold (`dpark`): no base is red.
  - The recheck row replaces `BLOCKED: the human's` for that pass, so it carries
    no `UNASKED:` line (`blocked-question-has-an-item`).
  - Paths match whole and literally, relative, without `..`; an
    entry that is a directory on the base is ignored; more than 10 = no
    RECHECK. No path is ever printed. A read that fails = the row of today.
  - `KNOBS`: the `JOHARNESS_DEFECT_RECHECK_HOURS` description names both kinds
    of block; name and default stay.
- `.claude/commands/orchestrator.md` — health table: one row above the
  human's-block row, `QUESTION RECHECK` → ref § Resume, in step 3 as one of
  this pass's spawns; the item is first read for an answer, as the human's-block
  row reads it, and an answer there or typed this turn goes to Relay
  instead. §3 Spawn's first bullet (the `PARKED` rows that go first) and the
  Never list's exception for a blocked item name this row too.
- `.agents/docs/orchestrator-reference.md` — § Resume: this row, RESUME
  mechanics, `next:` = `Recheck: base <sha12> changed a file your question
  rests on; merge origin/main, manager-reference.md § Question`, counted against
  `JOHARNESS_RESPAWN_LIMIT` only on a respawn.
- `.agents/docs/orchestrated.md` — The one stop: one paragraph on this recheck
  and its bound of 2; the `JOHARNESS_DEFECT_RECHECK_HOURS` row says it covers
  both.
- `.agents/harness/selftest/dispatch-park.sh` — the cases under Acceptance;
  `.agents/harness/selftest/orchestrated.sh` — needles for writing `rests:`, for
  deleting it on resume, and for the health row.

## Assumptions

- A1: only `defect:`, STARVED and awaited-pull-request blocks come back when the
  base moves, and a block a new `needs:` edge absorbs is released; any other
  stays the human's — evidence: `joharness.sh:dispatch_defect_state`,
  `joharness.sh:base_moved_since`, `joharness.sh:awaited_pr_merged`,
  `joharness.sh:release_edge` and `joharness.sh:BLOCKED: the human's` —
  confidence: high
- A2: a human's freeze found at merge is written with one fixed opening,
  `product: human-review label on PR #<n>` — evidence:
  `.agents/docs/manager-reference.md:human-review label on PR` — confidence:
  high. The same section's other block (the manager's own question, unanswered)
  has no fixed opening: only the deleted `rests:` line keeps it out
- A3: a block commit's time is read already — evidence:
  `joharness.sh:dispatch_block_ts` — confidence: high
- A4: that walk lists every merge that brought a change the branch lacks —
  evidence: `joharness.sh:dispatch_defect_state` walks the base so; the same
  walk with a pathspec missed 43 of 43 merges on this repo's history
  (verifier, 2026-12-21, git 2.43.0) — confidence: high
- A5: an extra frontmatter line in a workstream file reds nothing — evidence:
  `drafted:` is one (`joharness.sh:gr_field drafted`) — confidence: medium

## Out of scope

- A dependency that lands, and an answer that only adds `needs:`:
  `answered-block-wakes` (issue 896). This plan works without it.
- Guessing `rests:` for blocks written before this lands, or from a plan's
  `scope:`: they stay as today.
- Resuming the item with an answer: the recheck re-asks, its manager judges.
- `conflict:`, `stalled:` and every other reason.
- Deferred with issue 901's resolver role, by the requester's order: that role,
  a delegation knob, a timed default answer, and an agent withdrawing a posted
  question. This plan needs none of them. The part left undone means `Refs`, not
  `Closes`, on issue 901.
- A new knob, or any edit of `joharness.conf`.

## Acceptance

- `.agents/harness/selftest.sh` — exit 0 and `0 failed` on its count line, with
  new cases in `dispatch-park.sh`, each listed as passing, asserting:
  - a `product:` block whose `rests:` file changed on the base prints `QUESTION
    RECHECK` and takes one slot; with no slot it waits. The base moves by a
    `--no-ff` merge, the FIRST after the claim's base, with a commit on the
    claim dated after it: a plain commit, an earlier merge, or an older claim
    tip hides a broken walk;
  - `BLOCKED: the human's` stays when: another file changed; the branch already
    contains the change; the block is younger than the knob; the knob is 0;
    `rests:` is absent, `none`, a directory, holds `..`, or names 11 files;
  - each of `money:`, `credentials:`, `hardware:`, `core path:`, `github:`,
    `respawns:`, `conflict:` and `stalled:` with a changed `rests:` file prints
    no `QUESTION RECHECK`;
  - a change dated before the block that the branch does not contain prints
    `QUESTION RECHECK`;
  - a `product: human-review label on PR #<n>` block carrying an old `rests:`
    whose file changed stays `BLOCKED: the human's`, `next:` bare and in double
    quotes;
  - a third recheck is refused after two in the branch's history;
  - a block `RELEASE:` applies to still prints `RELEASE:`;
  - a `rests:` value holding `QUESTION RECHECK` or a newline escape forges no
    row.
  - a `rests:` file moved away on the base prints `QUESTION RECHECK`; a
    shallow clone whose walk meets a shallow root prints none;
  - two question rechecks at once print no `HOLD — red base`.
- `.agents/harness/selftest.sh` lists as passing three `orchestrated.sh`
  needles: a block writes `rests:`; every resume deletes it; the health row
  stands above the human's-block row. Text removed = `FAIL`.
- `git show origin/main:joharness.sh >joharness.sh; .agents/harness/selftest.sh`
  prints `FAIL` on the first `dispatch-park.sh` case above, then
  `git checkout joharness.sh`. No `FAIL` there = the case tests nothing.
- `grep -n 'QUESTION RECHECK\|human.s. Never respawn'
  .claude/commands/orchestrator.md` — the first at the lower line number; the
  other order = the row never matches.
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
- `orchestrator.md` is byte-bound (23589 of 23628 on 2026-12-22,
  `reading-budget.sh`): trim first, never raise the bound; the row goes there,
  the text in the reference.
- Harness commands never call the GitHub API: labels are the manager's read.
- `joharness.sh` and `dispatch-park.sh` are also edited by
  `blocked-question-has-an-item` (`UNASKED:` on the same `BLOCKED: the human's`
  row), `answered-block-wakes` (`release_edge`, which must win here) and
  `dispatch-next-keeps-hash` (how `cmd_dispatch` reads `next:`).
- § Question is also edited by the first two and `manager-search-before-block`;
  `answered-block-wakes` rewrites the same resume paragraph. The orchestrator
  docs are also edited by the first two and `stop-and-limit-recovery`.
