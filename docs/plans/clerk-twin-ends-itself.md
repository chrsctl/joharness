---
plan: clerk-twin-ends-itself
urgency: normal
agent: sonnet
effort: high
needs: none
requirement: none
issue: 907
scope: shared:joharness.sh, shared:.claude/commands/clerk.md, shared:.agents/harness/selftest/role.sh, shared:.agents/harness/selftest/clerk.sh, shared:.agents/harness/selftest/reading-budget.sh, shared:.agents/docs/orchestrated.md
---

## Goal

A clerk stopped by the twin check after its first push still reads IN FLIGHT,
and blocks the next pass (issue 907, findings 2 and 3). `clerk.md` §1 says
"report `TWIN: deferred`, exit"; the net-empty withdrawal and the `clerk-noop`
record that would end it are only in §4, which that pass never reads. The
command that says STOP must end the pass itself, as `role scout --twin`
already retires its claim.

## Scope

- `joharness.sh` `role_twin_run`, clerk arm — only when the STOP names
  another clerk branch and `<cur>` is itself one of the rows: end the pass.
  Commit with `git commit-tree`, parent `HEAD`, tree = that of
  `git merge-base HEAD origin/<base>`, message trailer `Clerk-End: twin`;
  push that commit to `refs/heads/<cur>` (no force; the working tree and the
  local ref stay as they are, so drafts survive). Print the pushed sha, then
  the last line `STOP: TWIN <other>` as today. Push refused: last line
  `STOP: TWIN <other>, and the end FAILED: <what still holds>`. A STOP for a
  failed fetch, an unreadable cadence or a missing own row ends nothing.
- `joharness.sh` `clerk_walk` — a fresh tip is `ended` also when its own
  commit carries a `Clerk-End:` trailer AND its net diff against the merge
  base is empty. No record ref is needed for it. The existing `clerk-noop`
  proof stays. Say both proofs in the comment above `clerk_walk` and in the
  `ended     :` heading `cmd_clerk` prints, which names only the record.
- `.claude/commands/clerk.md` §1 — `STOP: TWIN` has ended the pass: report,
  exit, push nothing more. §4's withdrawal and record stay for a pass with no
  plan.
- `.agents/harness/selftest/role.sh` — the sibling-sorting-first case: the
  pushed tip on origin has an empty diff and the trailer, and the next
  `./joharness.sh clerk` does not list that branch in flight, with no other
  action. A refused push says FAILED.
- `.agents/harness/selftest/clerk.sh` — trailer with a non-empty diff =
  in-flight; empty diff without trailer or record = in-flight (case (i)
  already); trailer and empty diff = `ended`, and `cadence` and `last read`
  are what they were before.
- `.agents/docs/orchestrated.md` — where it describes a `clerk` row ending,
  one sentence for the trailer.
- `.agents/harness/selftest/reading-budget.sh` — `clerk.md` was 15773 bytes
  against a bound of 15856 on 2026-12-22; raise its counted size if the edit
  passes it, and say why in the comment.

## Assumptions

- A1: `clerk_walk` reads `ended` only with a merged `clerk-noop` record at or
  after the tip — evidence: `joharness.sh:clerk_walk` — confidence: high
- A2: the clerk twin arm pushes nothing on STOP, the scout arm retires —
  evidence: `joharness.sh:role_twin_run` — confidence: high
- A3: a `clerk-noop` record dates the cadence and the last issue read —
  evidence: `joharness.sh:clerk_due` and `joharness.sh:clerk_last_read` —
  confidence: high. So a twin must NOT write one: it read nothing to a
  verdict, and the record would mark issues as read.

## Out of scope

- A separate `role clerk --end` command (plan `clerk-twin-by-issue` adds one
  if it needs it).
- Comparing issues instead of passes (`clerk-twin-by-issue`).
- Branch names (`clerk-unique-branch-name`).
- Deleting any branch: human-only.
- Retro's and scout's twin arms.

## Acceptance

- `./joharness.sh ci` — `ci: pass`. With `joharness.sh` as on `origin/main`
  these new cases fail: the pushed end commit, the `ended` row from the
  trailer, the FAILED line. The two in-flight cases pass on both.
- `./joharness.sh verify` — `0 failed`.
- Consumer check (ships): in a consumer, `./joharness.sh role clerk --twin`
  on the later of two pushed clerk branches ends on `STOP: TWIN <other>`, and
  `./joharness.sh clerk` then lists only `<other>`.

## Where to look

- `joharness.sh:role_twin_run` — the arm to change.
- `joharness.sh:role_retire_run` — the scout precedent and its FAILED line.
- `joharness.sh:clerk_walk` — the `ended` proof.
- `.agents/harness/selftest/role.sh:a same-cycle sibling sorting first stops the clerk`

## Traps

- NEVER `push -f`; never delete a branch.
- A test for a fix must FAIL without it.
- `clerk.md` is also edited by `clerk-verdict-per-issue`,
  `blocked-question-has-an-item`, `clerk-unique-branch-name` and
  `clerk-twin-by-issue`; `reading-budget.sh` by several queued plans.
