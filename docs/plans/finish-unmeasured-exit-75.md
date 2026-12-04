---
plan: finish-unmeasured-exit-75
urgency: normal
agent: opus
effort: high
needs: none
requirement: none
serves: all
issue: none
scope: shared:joharness.sh, .agents/harness/selftest/checks.sh, shared:.agents/harness/AGENTS.md, .agents/docs/consumer-repos.md
---

## Goal

Loop step 7 says the behind-main measurement is taken from a fresh fetch,
and "fails = unmeasured, retry". `finish` does not do that. When the fetch
of the base fails, `checks_gate` goes on measuring against the stale
`origin/main` ("as of the last fetch") and `checks_level_end` prints
`UNMEASURED at end of run` and stays green. So a network failure can end
in `finish: pass`, which is the merge signal. Gas City's check contract
separates the two cases: exit 0 passes, exit 75 means "infrastructure
failed, re-run, no attempt spent", and neither is a pass. After this plan
`finish` under `JOHARNESS_CHECKS=local` (the only mode that fetches) exits 75 with a verdict line saying UNMEASURED whenever a base
fetch it relies on fails, and step 7 tells a manager that 75 means retry
the command, never merge.

## Scope

- `joharness.sh`:
  - `run_check` — a check returning 75 is UNMEASURED: neither a fail nor a
    skip. Record it in new globals `CHECK_UNMEASURED` (count) and
    `CHECK_UNMEASURED_NAMES`, print its output as a failure would.
  - `checks_gate` — when `HANDOVER_FETCH` is on (default) and the
    base fetch fails, print `  level        UNMEASURED: the fetch of <ref>
    failed`; the refusals (uncommitted, unpushed, behind) still run and
    their red wins (return 1); then return 75 BEFORE the suites: a run
    that cannot certify would spend the local-check budget and erase the
    last green and certificate (verifier r13, r14).
  - `checks_level_end` — the failed-fetch branch returns 75 instead of 0;
    keep its two printed lines, reworded "level stands as measured at the
    start" → "retry finish; never merge on this run".
  - `cmd_finish` — at the verdict: any fail = today's `finish: FAIL …`
    (exit 1); else any UNMEASURED = `finish: UNMEASURED (<names>): a fetch
    failed; retry, never merge on this run` and return 75; else today's
    pass line. The start-of-run `decide_ref` failure (no base ref at all)
    stays a `die` (exit 1): that is a checkout problem, not a transient one.
  - `HANDOVER_FETCH=0` (fetch switched off) changes nothing: no fetch, no
    UNMEASURED.
  - `JOHARNESS_CHECKS=local` certificate, green file and retest-green
    file: never written on an UNMEASURED run. They are written before
    `checks_level_end` (so `checks_outrun` reads them): an end-fetch 75
    removes the ones this run wrote.
  - `cmd_ci` shares `run_check`: ci keeps exit 0/1, so it folds an
    UNMEASURED check into its FAIL (a 75 there is never `ci: pass`).
- `.agents/harness/selftest/checks.sh` — `JOHARNESS_CHECKS=local` cases on
  a branch pushed to a real origin, whose URL is then `git remote set-url`
  to a path that does not exist (fetch fails at once; remote-tracking refs
  stay, so the branch is not UNPUSHED). Case names carry "UNMEASURED" or
  "unmeasured" (the fails-without-fix grep counts them):
  1. otherwise-green branch → `finish` exits 75 and prints
     `finish: UNMEASURED`. FAILS ON BASE (prints pass, exit 0).
  2. same run: no suite runs, the last green and certificate stand; with
     none standing, none is written. FAILS ON BASE.
  3. with a real red too (e.g. an uncommitted path) → exit 1, `finish: FAIL`.
  4. `HANDOVER_FETCH=0` → today's verdict unchanged.
  5. start fetch fine, END fetch fails (a `local-check` breaks the origin
     URL mid-run) → `finish: UNMEASURED`, no certificate or green left.
- `.agents/harness/AGENTS.md` step 7, the "branch 0 behind" bullet: beside
  the manager's own fetch rule ("fails = unmeasured, retry", kept), add
  that `finish` exit 75 / `UNMEASURED` = retry, never merge. Bound: 7228
  bytes (`reading-budget.sh`, 6571 + 10%); today 7018. Net growth ≤ 40 bytes.
- `.agents/docs/consumer-repos.md` § Local checks — one short paragraph:
  exit codes of `finish` (0 pass, 1 fail, 75 unmeasured) and what a manager
  does with each. Bound 27484 (24986 + 10%), today 27482: make room by
  moving past (`git show` citations, GROUNDED notes) out, never the bound.

## Assumptions

- A1: a failed base fetch in `checks_gate` is silent and measurement continues on the stale ref — evidence: `joharness.sh:checks_gate`, the `fresh="as of the last fetch"` line — confidence: high
- A2: `checks_level_end` returns 0 on a failed fetch — evidence: `joharness.sh:checks_level_end` — confidence: high
- A3: `run_check` treats any rc other than 0 and 3 as a fail — evidence: `joharness.sh:run_check` — confidence: high
- A4: nothing reads `finish`'s exit code other than the session running it — evidence: `git grep -n "finish" -- .github .agents/harness/*.sh` shows no caller that branches on its code — confidence: medium; the manager runs that grep and records the hits

## Out of scope

- `ci` and `verify` exit codes. One command first; extend once it holds.
- Retrying the fetch inside `finish`. The caller retries; `finish` reports.
- `dispatch`, `release` and other read paths that warn on a failed fetch.
- GitHub Actions: `JOHARNESS_CHECKS=local` repos only run `finish` here.

## Acceptance

- `.agents/harness/selftest.sh` — 0 failed; the four cases in it.
- Fails without the fix: commit the build, then
  `git show "$(git merge-base HEAD origin/main)":joharness.sh > joharness.sh && .agents/harness/selftest.sh 2>&1 | grep -c '^  FAIL .*UNMEASURED\|^  FAIL .*unmeasured'; git checkout HEAD -- joharness.sh`
  — 2 or more (cases 1 and 2); quote them in the workstream file.
- In a scratch clone, branch pushed, then `origin` URL set to a path that does not exist, `JOHARNESS_CHECKS=local ./joharness.sh finish; echo rc=$?` prints a `finish: UNMEASURED` line and `rc=75`. Quote it.
- `wc -c < .agents/harness/AGENTS.md` — at most 7228.
- `./joharness.sh ci` — `ci: pass`; `./joharness.sh verify` — 0 failed.
- SHIPS: in a consumer after sync, `JOHARNESS_CHECKS=local ./joharness.sh finish` with an unreachable `origin` exits 75.

## Where to look

- `joharness.sh:cmd_finish` — verdict lines.
- `joharness.sh:checks_gate` — the first fetch.
- `joharness.sh:checks_level_end` — the end fetch.
- `joharness.sh:run_check` — rc mapping.
- `.agents/harness/AGENTS.md:branch 0 behind fresh-fetched` — step 7 rule.
- `.agents/docs/consumer-repos.md:Local checks` — the doc.
- `.agents/harness/selftest/checks.sh` — existing finish fixtures.

## Traps

- This is the merge gate: a false green merges unmeasured work. A real red
  must still beat UNMEASURED.
- `verify` must pass: the diff touches `joharness.sh`.
- Plans `retire-outcome-trailer`, `audit-records-session-cost`,
  `verifier-tree-fence`, `docs-name-no-plan-stem` and
  `finding-routes-no-body-only` also edit `joharness.sh`: merge
  `origin/main` in, never rebase.
- Never raise a reading-budget bound to fit text.
- Plan `trust-boundaries` may add a link to `.agents/harness/AGENTS.md`:
  re-measure its budget after merging `origin/main`.
