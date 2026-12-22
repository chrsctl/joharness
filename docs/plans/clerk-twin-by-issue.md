---
plan: clerk-twin-by-issue
urgency: normal
agent: opus
effort: high
needs: clerk-twin-ends-itself
requirement: none
issue: 907
scope: shared:joharness.sh, shared:.claude/commands/clerk.md, shared:.agents/docs/orchestrated.md, shared:.agents/docs/orchestrator-reference.md, shared:.agents/harness/selftest/role.sh, shared:.agents/harness/selftest/clerk.sh, shared:.agents/harness/selftest/reading-budget.sh
---

## Goal

The clerk twin check compares passes, not issues (issue 907, finding 1): an
ordered pass and a regular one with no shared issue stop each other, and
finished drafts are thrown away. A pass must say which issues it takes, and
be stopped only for those another pass holds. That includes starting: an
ordered pass must get past the prelude while a claimed pass is in flight.

## Scope

- `joharness.sh` — `role clerk --claim <N,...>`: an empty commit with trailer
  `Issues: <N>, <M>` on the pass's own clerk branch, pushed at once, then the
  twin check, one command. A second claim on one branch is a STOP. Pushed
  first, the local ref moved after: a refused push leaves no claim, so a
  retry is a first claim. `--claim` and `--end` refuse any branch but a
  `clerk-<digit>` one; `--end` refuses a branch origin does not hold.
- `joharness.sh` `role_start_stop` — today any `IN FLIGHT` line stops the
  prelude. Role clerk with `--ordered`: no stop when every in-flight row holds
  a claim. A row without one, or no `--ordered`, stops as today. `clerk.md`
  §0 and the prose in `.agents/docs/orchestrated.md` that call `--ordered` a
  no-op for clerk and in-flight an exit: correct both.
- `joharness.sh` `cmd_clerk` — print `claiming  : #<N> (<branch>)`, one line a number,
  for each in-flight claim, after the `claimed` block (`role_rows` stops at
  the first line that is no row).
- `joharness.sh` `role_twin_run`, clerk arm — a row's claim is the `Issues:`
  trailer in its commits since the merge base. One total order over the rows:
  claimed before unclaimed; claimed by claim commit time then branch name;
  unclaimed by name. Both claimed: the later loses only the shared numbers.
  Also dropped: a number a plan on the freshly fetched base names (a pass
  that merged is no row any more). Print `dropped   : #<N> held by <other>`
  per number, last line `GO <branch>`; nothing left = `STOP: TWIN <other>`,
  ending the pass (`clerk-twin-ends-itself`). For a number the base names,
  `<other>` is
  `origin/<base>`, and that STOP pushes the end commit too. The base is
  weighed first, then the earlier rows in order; a number prints once, held
  by the first that names it. Losses of both
  kinds: the STOP names the first clerk branch that took one. A claim that
  cannot be read = STOP, nothing ended. Either side unclaimed: the
  later stops whole. `clerk_twin_rows`'s one passed-over row stays passed
  over.
- `joharness.sh` `clerk_walk` — a branch holding an `Issues:` claim is NOT
  `ended` by a `clerk-noop` record: a claim-only branch has an empty diff and
  any other pass's record would end it. Only a `Clerk-End:` tip ends it.
- `joharness.sh` — `role clerk --end`: the same end commit and push, for a
  claimed pass that finishes with no plan (§4 then pushes the record).
- `.claude/commands/clerk.md` — §1/§2: claim after picking the batch and
  before §3 (no verdict comment before the claim); skip a number another
  branch is `claiming`. No claim (empty batch) = no `--twin` re-run.
  `--twin` runs again before the first verdict comment and before the pull
  request (a claim pushed late shows only then), removing any plan for a
  dropped number; re-read an issue's comments before posting on it. Every
  exit after `--claim` with no pull request runs `--end`, any other `STOP:`
  included, `the end FAILED` too; §4's no-plan route is `--end`, then the record. After merging
  `origin/main` in, run `curate --apply` again, and search unmerged clerk
  branches for a plan on the same failure (`plans.md`, What identifies a
  plan) before the pull request.
- `.agents/docs/orchestrated.md` — the clerk rows' text to match.
- `.agents/docs/orchestrator-reference.md` — only its sentence that `--ordered`
  skips the clock and nothing else.
- Selftests in `role.sh` and `clerk.sh`: an ordered prelude
  beside one claimed pass = `GO`; a number a plan on the base names is
  dropped; every claimed number named by the base = `STOP: TWIN
  origin/<base>` and a pushed `Clerk-End:` tip; different issues = both `GO`; one
  shared = only the later drops it, and only it; all shared = the later
  ends; no claim = today's cases unchanged; a claim-only branch plus a newer
  record = in-flight.
- `.agents/harness/selftest/reading-budget.sh` — raise `clerk.md`'s counted
  size for the rules above; say why in the comment.

## Assumptions

What else rests on one clerk at a time (issue 907 asks to check first).
Verdict: the merge is already serial (Loop step 7, 0 behind right before
merge), so no new lock on it is planned.

- A1: numbered registries already cope with two open pull requests: every
  branch holding an unmerged line re-reads after each merge of the base —
  evidence: `.agents/docs/plans.md:Numbered artefacts` — confidence: high
- A2: `curate --apply` rewrites every unclaimed plan, not only the pass's
  own, so two passes may edit one file; the edit is derived, so a re-run
  after the reconcile settles it — evidence: `joharness.sh:cmd_curate` —
  confidence: medium
- A3: the cadence and `last read` are dated from the newest landed clerk
  merge; two landings leave the newer one dating — evidence:
  `joharness.sh:clerk_landed` and `joharness.sh:clerk_last_read` —
  confidence: high
- A4: `yielded` acts only with exactly ONE clerk in flight, so two stuck
  passes leave a defect park without an early clerk until
  `JOHARNESS_CLERK_STALE_HOURS`. Accepted here, not changed — evidence:
  `joharness.sh:clerk_yield` — confidence: high
- A5: audit and trace hold on ANY in-flight clerk row, dispatch spawns none
  while one is; unchanged — evidence: `joharness.sh:role_suppressed` and
  `joharness.sh:cmd_dispatch` — confidence: high
- A6: one defect filed twice, split over two passes, is caught only by the
  search of unmerged branches, not by the twin check — evidence:
  `.claude/commands/clerk.md:One defect filed twice` — confidence: medium

## Out of scope

- Raising how many clerks dispatch spawns.
- Refilling a batch after a dropped number.
- `clerk-sweep.md`: two passes may post one `STILL RED` twice, as two passes
  in a row already do.
- Changing the `yielded` rule (A4).
- Any other line of `.agents/docs/orchestrator-reference.md`: an orchestrator still spawns no
  ordered clerk while dispatch shows one in flight. Only a pass started by
  other means gets past the prelude.
- A lock on the merge.
- Sizing an ordered pass's batch (issue 892).
- Changing what dates `last read`.

## Acceptance

- `./joharness.sh ci` — `ci: pass`; the different-issues case prints
  `FAIL` in `./.agents/harness/selftest.sh` once `git checkout origin/main --
  joharness.sh` put the old command back (restore it after).
- `./joharness.sh verify` — `0 failed`; any other count is red.
- Consumer check (ships): two clerk branches in a consumer claiming different
  numbers (`./joharness.sh role clerk --claim <N>` on each) both read `GO` on
  `./joharness.sh role clerk --twin`; `STOP: TWIN` on either is the failure.
  Run by the selftest's fixture clones, which carry no selftest of ours.

## Where to look

- `joharness.sh:role_twin_run` and `joharness.sh:clerk_twin_rows`.
- `joharness.sh:clerk_walk`.
- `.claude/commands/clerk.md:## 4. Pull request`.
- `.agents/harness/selftest/role.sh:the one clerk in flight reads GO on --twin`

## Traps

- NEVER relax the merge gate.
- A test for a fix must FAIL without it.
- `clerk-twin-ends-itself` adds the end commit this reuses; read its code.
- `clerk.md` is also edited by `clerk-unique-branch-name` (its second
  `--twin` run and its drop of a base-named plan are the ones built here),
  `blocked-question-has-an-item` and `clerk-sweep-lists-retired`.
