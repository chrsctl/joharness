---
plan: retire-outcome-trailer
urgency: normal
agent: sonnet
effort: high
needs: none
requirement: none
serves: all
issue: none
scope: shared:joharness.sh, .agents/harness/selftest/retire-outcome.sh, shared:.agents/harness/selftest.sh, shared:.agents/docs/manager-reference.md, .agents/docs/plans.md
---

## Goal

A plan leaves the queue by having its file deleted, and nothing records
why. "Built and merged", "found already done" and "obsolete, deleted by
curate" look the same in history; the audit's C2 runner has to infer
"no change" from paths (`N/A, no change`), and a reader of a retired
stem cannot tell a no-op from a ship without reading the diff. Gas City
makes closing a work unit name its outcome (`gc.work_outcome`:
shipped, no-op, blocked, abandoned) and checks that "shipped" points at
real code. joharness's equivalent: every commit that deletes a plan file
carries a git trailer `Outcome: shipped` or `Outcome: no-op`, and `ci`
checks it against the branch's diff. History, not a file, so it survives
the retire, as `Churn-research:` does. Blocked and abandoned already have
`status:` in the workstream file and never delete a plan, so they are out.

## Scope

- `joharness.sh` — new function `lint_retire_outcome`, registered in
  `check_call` and run by `cmd_ci` as stage `retire outcome`, directly
  after `run_check "plans on this branch" lint_plans_in_diff`.
  - Base: the merge base of `HEAD` and the same ref `lint_plans_in_diff`
    uses (reuse its way of finding it); none = print `  not measurable
    here (no merge-base with <ref>)` and return 0, as it does.
  - Retire commits: non-merge commits in `<base>..HEAD` whose diff deletes
    a path matching `^docs/plans/[^/]+\.md$` other than `RETIRED.md`,
    `TEMPLATE.md`, `README.md`.
  - Each must carry exactly one `Outcome:` trailer (read with
    `git log -1 --format='%(trailers:key=Outcome,valueonly,unfold)'`),
    value `shipped` or `no-op` (case-sensitive, trimmed). Missing, two, or
    another value = red line `  <short sha>: deletes docs/plans/<stem>.md
    with no Outcome: trailer (shipped|no-op)` or `… Outcome: '<v>' is not
    shipped|no-op`.
  - "Code" = any path changed in `<base>..HEAD` (`git diff --name-only
    <base> HEAD`) outside `docs/handover/`, `docs/plans/`,
    `docs/research/`, `docs/product/`. `shipped` with no code = red
    `  <sha>: Outcome: shipped but the branch changes only queue files`;
    `no-op` with code = red `  <sha>: Outcome: no-op but the branch changes
    <first code path>`.
  - Pass prints nothing (`run_check` stays quiet on green).
  - Failure footer: one line citing `.agents/docs/plans.md` § Lifecycle.
- `.agents/harness/selftest/retire-outcome.sh` — new topic, listed in
  `SELFTEST_TOPICS` in `.agents/harness/selftest.sh` (alphabetical
  position or where the list's comment says). Scratch repo with a `main`
  and branches; cases, each its own `expect`/`refute`:
  1. deletes a plan, no trailer → red. FAILS ON BASE (stage missing).
  2. `Outcome: shipped` + a code path → green.
  3. `Outcome: shipped`, only `docs/` queue paths → red.
  4. `Outcome: no-op`, only queue paths → green.
  5. `Outcome: no-op` + a code path → red.
  6. deletes `docs/plans/RETIRED.md` content line only (file kept) → not judged.
  7. two `Outcome:` trailers → red.
  8. `Outcome: Shipped` → red.
  On base, every red case is missing its red: Acceptance runs it.
- `.agents/docs/manager-reference.md` — where the retire commit is
  described (grep `retire commit`; § Carried plan at retire and the
  Loop's retire step it points to): the retire commit carries
  `Outcome: shipped` or `Outcome: no-op` as a trailer, one line, with the
  rule above. Do NOT edit `.claude/commands/manager.md` (1 byte of
  reading budget left).
- `.agents/docs/plans.md` § Lifecycle, the **Done** bullet — one sentence:
  the deleting commit carries the trailer; `ci` stage `retire outcome`
  checks it; curate's and the clerk's deletions included.

## Assumptions

- A1: no stage reads a trailer on plan deletes today — evidence: `git grep -n "Outcome" -- joharness.sh` on the base prints nothing — confidence: high
- A2: trailers are readable with `%(trailers:key=…,valueonly,unfold)`, as `Churn-research` is — evidence: `joharness.sh:Churn-research` — confidence: high
- A3: every plan deletion (manager retire, curate DECLUTTER, clerk, carried plan) lands through a branch whose `ci` runs — evidence: `.agents/docs/plans.md` § Lifecycle ("Stale plan … small PR") — confidence: medium
- A4: `lint_plans_in_diff` already resolves the base ref and handles a missing merge base — evidence: `joharness.sh:lint_plans_in_diff` — confidence: high

## Out of scope

- `blocked` and `abandoned` outcomes: they live in `status:` and delete no plan.
- Back-filling trailers on retired history: only `<base>..HEAD` is read.
- Teaching `c2-run.sh` or `retro --audit` to read the trailer: a later plan once rows carry it.
- Any edit to `.claude/commands/manager.md`, `joharness.conf`, `.github`.

## Acceptance

- `.agents/harness/selftest.sh` — 0 failed; topic `retire-outcome` in it.
- Fails without the fix: commit the build, then
  `git show "$(git merge-base HEAD origin/main)":joharness.sh > joharness.sh && .agents/harness/selftest.sh 2>&1 | grep -c '^  FAIL .*retire'; git checkout HEAD -- joharness.sh`
  — 1 or more; quote the lines in the workstream file.
- This branch's own retire commit carries `Outcome: shipped`, and
  `./joharness.sh ci` — `ci: pass` with stage `retire outcome` run
  (`./joharness.sh ci -v | grep -c '== retire outcome'` prints 1).
- SHIPS: in a consumer after sync, a branch deleting a plan file with no
  trailer gets `ci` red on stage `retire outcome`.

## Where to look

- `joharness.sh:cmd_ci` — stage order.
- `joharness.sh:check_call` — registration.
- `joharness.sh:lint_plans_in_diff` — base resolution, plan path filter.
- `joharness.sh:Churn-research` — trailer reading precedent.
- `.agents/harness/selftest.sh:SELFTEST_TOPICS=(` — topic list.
- `.agents/docs/manager-reference.md:## Carried plan at retire` — retire wording.
- `.agents/docs/plans.md:## Lifecycle` — Done bullet.

## Traps

- Plan `finding-routes-no-body-only` also edits `joharness.sh` and
  `.agents/docs/manager-reference.md`; plans `finish-unmeasured-exit-75`,
  `audit-records-session-cost`, `verifier-tree-fence` and
  `docs-name-no-plan-stem` edit `joharness.sh` too: merge `origin/main`
  in, never rebase.
- Test for a fix must FAIL without it.
- Your own retire commit is checked by your own `ci`.
