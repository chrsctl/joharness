---
plan: repass-reads-every-own-record
urgency: normal
agent: opus
effort: high
needs: none
requirement: none
serves: all
issue: 1077
scope: shared:joharness.sh, shared:.agents/harness/selftest/review.sh, .agents/harness/selftest/feedback.sh, .agents/harness/selftest/upstream.sh
---

## Goal

`review` must not miss a verifier re-pass, nor hide the fix from it, because
the branch has more than one workstream record or moved one (issue 1077, the
four points plan `branch-own-record-pick` left).

## Scope

- `joharness.sh` — one new helper that prints the SET of records to read: the
  pick of `fb_workstream_at`, plus every record `fb_added` names that the
  first-parent line also shows as added (`git log --first-parent -m
  --no-renames --diff-filter=A`), then minus every SUPERSEDED one, the pick
  included. Superseded = the commit that removes it (first-parent line, `-m`,
  `--no-renames`) also adds a record `fb_added` names (never one of main's own,
  merged in). A retire commit adds none, so a retired record stays in the set,
  read at its last version.
- `joharness.sh:review_repass_owed` — each record of the set that holds an
  unpassed `(verifier)` `fixed` finding prints its own owed line: its ids, its
  pass range, its merge base. A pass line clears its own record only. Exception:
  a record the line removed owes nothing itself when other records the
  range added, superseded ones too, held the same owing bullets at that removal or at
  any later commit of the line (a rename in several commits: its own pass line
  has no file to go to). Several records read: the line ends in the record's path.
- `joharness.sh:review_repass_owed` — the fix-commit search. The searched line
  is the raw first physical line of the bullet that set `first` (not the folded
  text `fb_findings` prints, and not the first `- rN:` in the file). `- rN:` is
  searched in that record, its old names, and every record the branch's
  first-parent line wrote, edits included (`--first-parent --no-merges
  --diff-filter=AM`, plus `ws_merge_adds --first-parent`; never `-m`, which counts
  what a merge brought). A finding whose id is not `rN`
  (test with `fb_keyable`): both searches skipped, the merge base printed.
- `joharness.sh:fb_collect` and `joharness.sh:cmd_upstream` — read the findings
  of every record of the same set, an identical finding line counted once per
  edge. `cl_merged_claims` keeps the one pick.
- `.agents/harness/selftest/review.sh`, `.agents/harness/selftest/feedback.sh`,
  `.agents/harness/selftest/upstream.sh` — the cases under Acceptance.

## Assumptions

- A1: points 1, 2, 3 and two shapes of point 4 reproduce — evidence: scratch
  repos run with `JOHARNESS_REVIEW=on ./joharness.sh review` at origin/main
  4660580a (2026-12-25), shapes under Acceptance — confidence: high
- A2: the common-ancestor step for two parallel writes has no failing test —
  evidence: keeping the older-or-picked commit instead of the `merge-base` when
  neither write is an ancestor of the other, `review.sh` alone gave `415
  passed, 0 failed` at 4660580a — confidence: high
- A3: reading the set fixes points 1 to 3 without telling an inherited record
  from the branch's own, which three earlier approaches failed at — evidence:
  the issue body; the design is NOT built — confidence: medium
- A4: every existing case stays green with the set — evidence: a throwaway
  build of this rule at 4660580a passed 561/0 (command not recorded; `review.sh` with the
  runner's own cases is 415); the same rule
  without the first-parent filter reds `a merged side branch's fix owes this
  branch nothing` (verifier, 2026-12-25). The later bullets (raw line, one owed
  line per record, `feedback` dedupe) are not built — confidence: medium. A
  case that cannot stay green: stop, record it and why in `## Decisions`, and
  change the set rule, never the case.

## Out of scope

- Deciding whether a renamed record is inherited. The set over-reads instead:
  an inherited record renamed by the branch, holding an unpassed finding, now
  owes a pass. An extra pass costs less than a missed one.
  So does a side branch's record merged in alive: it is in this branch's tree.
- A commit that removes one record and adds an unrelated one: read as a rename.
- A finding moved to another record, then deleted there with no pass line, or
  lost in that record's own rename: no debt, as in a record that never moved.
- `cl_merged_claims` and the finding lints (`lint_ws_content`,
  `lint_ws_in_diff`, `fin_own_ws`).
- Matching a finding id to its fix per record: `feedback` and `upstream` match
  ids per edge, so two records reusing `r1` share the paths. Known limit.

## Acceptance

Each case below is new. `r1F` = `- r1: (verifier) x (fixed)`. Cases marked
FAILS must fail on the unfixed `joharness.sh`.

- `main` holds `aother.md` with no debt. Branch adds `own.md` (`r1F`), then
  `git mv aother.md zz.md`: `review` prints `verifier re-pass owed: r1`. FAILS.
- `own.md` with `r1F`, then `two.md` with `- r1: y (no change)`: `review`
  prints `verifier re-pass owed: r1`. FAILS.
- `own.md` with `r1F`; a clone renames it to `zown.md` and adds the pass line;
  the branch merges the clone with `--no-ff`: no `re-pass owed` line. FAILS.
- `main` holds `aother.md`. A commit appends `- r11: (verifier) w (fixed)` to
  it; the next adds `zz.md` with `- r11: (verifier) w (fixed: guard added)`:
  the printed `merge base` is the parent of the first commit. FAILS.
- Same, `zz.md` holding the identical owing line and, above `## Review`, a
  `## Notes` bullet `- r11: unrelated`: the same merge base. FAILS.
- A finding wrapped over two physical lines, written by a side commit before
  the branch writes the same one: the printed merge base is before the side's
  write. Green today; guards the raw-line search.
- Parallel writes of one finding: the side writes `aside.md` (`r1F` plus a
  pass line) FIRST by commit date; the branch commits something, then writes
  `own.md` with `r1F`, then merges the side. The printed merge base is before
  both writes. Green today; FAILS with the `merge-base` step of A2 replaced by
  either write's own commit (`${c:-$f}`, `${f:-$c}`): the side commits first too.
- An unrelated commit, then `own.md` with `- (verifier) x (fixed)`: the printed
  merge base is `git merge-base HEAD origin/main`. Green today.
- The second shape with the `own.md` commit also adding `src.sh`, merged:
  `feedback src.sh` lists the finding of `own.md`. FAILS.
- The same shape, the fix on a path canonical owns (`.agents/harness/thing.sh`):
  `upstream` run for that edge reports that finding. FAILS.
- `own.md` with `r1F` copied to `zown.md`, both retired in one commit, merged:
  `feedback` counts 1 finding, not 2. Green today; guards the dedupe.
- `own.md` with `r1F` copied to `zown.md`, `own.md` deleted in its own commit,
  the pass line added to `zown.md`: no `re-pass owed` line. Same for `own.md`
  deleted, then `zown.md` added with both. Green today; guards the exception.
- The branch edits only an inherited record (r9 fixed); main retires it and adds
  another; the branch merges main: `re-pass owed: r9`. Green today.
- Every existing case of the topics `review`, `feedback` and `upstream` stays
  green.
- `./joharness.sh ci` — `ci: pass`; runs every case above (`.agents/harness/selftest.sh`,
  whose last line reads `0 failed`; any other count is red).
- `./joharness.sh verify` — 0 failed. `joharness.sh` ships to consumers.

## Where to look

- `joharness.sh:fb_old_names` — already lists records deleted while the picked
  one lived on.
- `joharness.sh:fb_added` — what "added by the branch" means.
- `joharness.sh:rp_first_write` — the fix-commit search.
- `.agents/harness/selftest/review.sh:rn_split` — fixtures for moved findings.

## Traps

- A test for a fix must FAIL without it.
- NEVER skip, disable or quarantine a test to get green.
- Searching `- rN:` in ALL of `docs/handover` reds two cases of plan
  `repass-after-main-merge` (a side branch's own r7): first-parent only.
- A `FEEDBACK` cache may hold the old one-record counts
  (`JOHARNESS_FEEDBACK_CACHE`): check its key before trusting a number.
