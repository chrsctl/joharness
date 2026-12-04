---
plan: c2-run-keeps-first-list-valid
urgency: urgent
agent: sonnet
effort: high
needs: none
requirement: none
serves: all
issue: none
scope: .agents/scripts/c2-run.sh, .agents/harness/selftest/c2-run.sh
---

## Goal

Audit question C2 ("does the branch's test FAIL without its change?") has
measured nothing since 2026-10-29: every C2 row in `docs/conduct-log.md`
that ran the runner reads `NO EVIDENCE` with `first name not listed:
bootstrap-consumer` (or `dispatch-branch-plans`). `c2_restrict` trims
`SELFTEST_TOPICS` to the touched units but leaves `SELFTEST_FIRST` whole,
and `selftest.sh:selftest_first_problems` makes any listed-first name that
is not in the trimmed list FATAL at top level, so all three runs exit 1
before a case runs. The fixture never saw it: it blanks `SELFTEST_FIRST`.
After this plan the runner keeps `SELFTEST_FIRST` consistent with the list
it builds, and the fixture carries a non-empty `SELFTEST_FIRST` so the
selftest fails the old runner.

## Scope

- `.agents/scripts/c2-run.sh:c2_restrict` — after computing `list`, also
  read `SELFTEST_FIRST` with `c2_list "$t" SELFTEST_FIRST` (an empty or
  absent array is fine: `c2_list` failing on it must not end the run with
  `NO EVIDENCE: lists`; treat a failed read of `SELFTEST_FIRST` as empty),
  keep only the names that are in `list` AND are the first topic of their
  kept unit (a chain member after the first never is; the kept chains are
  `kchains`), and write the array back in the same `awk` pass that rewrites
  `SELFTEST_TOPICS` and `SELFTEST_CHAINS`: new rule
  `/^SELFTEST_FIRST=\(/ { print; <kept names, two-space indented, one per line>; skip = 1; next }`.
  Update the header comment's `Runs the selftest units …` paragraph with
  one sentence saying the first-list is trimmed with the topics.
- `.agents/harness/selftest/c2-run.sh` — the fixture base's `awk` that
  writes `/^SELFTEST_FIRST=\(/ { print; skip = 1; next }` (an empty array)
  instead writes two names: `c2-chaina` (first topic of the chain unit
  `c2-chaina c2-chain`) and `c2-fix`. Both are valid at the fixture's top
  level, and every stem but `fix` and `chain` trims `c2-fix` out, which is
  what reds the old runner. Add one case: `expect "c2-run: a first-listed
  topic outside the sample never kills the run" …` on the `direct` stem's
  (or any stem other than `fix`'s) output, asserting its `fix:` run line
  does not contain `first name not listed`. Existing expectations keep
  their direction; none is weakened.

## Assumptions

- A1: the real list holds names the trimmed list drops, so the selftest exits 1 at `first name not listed` — evidence: `.agents/harness/selftest.sh:selftest_first_problems`, `.agents/harness/selftest.sh:SELFTEST_FIRST=(`, conduct-log rows dated 2026-10-29 to 2026-12-04 — confidence: high
- A2: `c2_restrict` rewrites only `SELFTEST_TOPICS` and `SELFTEST_CHAINS` — evidence: `.agents/scripts/c2-run.sh:c2_restrict` — confidence: high
- A3: the fixture hides it by emptying `SELFTEST_FIRST` — evidence: `.agents/harness/selftest/c2-run.sh`, the line `/^SELFTEST_FIRST=\(/ { print; skip = 1; next }` — confidence: high
- A4: a FIRST name with no unit in the run is ignored only inside a fixture; at top level (which c2-run's three runs are) it is fatal — evidence: comment above `SELFTEST_FIRST=(` in `.agents/harness/selftest.sh` — confidence: high

## Out of scope

- Re-auditing the 18 `NO EVIDENCE` rows. `retro-audit.md` says edit no
  earlier row; the next audit samples new branches. The pull request body
  lists the affected stems for the human.
- Relaxing `selftest_first_problems` (making an unlisted FIRST name a
  warning). The fatal check guards the real list; the runner is what is
  wrong.
- Any other change to the C2 verdict grammar or `retro-audit.md`.

## Acceptance

- `.agents/harness/selftest.sh` — last line counts 0 failed.
- Fails without the fix: commit the build, then
  `git show "$(git merge-base HEAD origin/main)":.agents/scripts/c2-run.sh > .agents/scripts/c2-run.sh && JOHARNESS_SELFTEST_JOBS=1 .agents/harness/selftest.sh 2>&1 | grep -c '^  FAIL .*c2-run'; git checkout HEAD -- .agents/scripts/c2-run.sh`
  — prints a number of 1 or more; `git status --short .agents/scripts` prints nothing after. Quote the FAIL lines in the workstream file.
- `.agents/scripts/c2-run.sh role-start-repair-in-code 2>&1 | tail -1` —
  the runner line is not `NO EVIDENCE: …`, and
  `.agents/scripts/c2-run.sh role-start-repair-in-code 2>&1 | grep -c 'first name not listed'`
  prints `0`. Quote both in the workstream file with the date.
- `./joharness.sh ci` — last line `ci: pass`.
- SHIPS: `.agents/scripts/c2-run.sh` syncs to consumers; in a consumer,
  `.agents/scripts/c2-run.sh <a retired stem with a selftest change>` prints
  no `first name not listed` line.

## Escape

1. **Entry** — `cb4efd7b` (2026-10-28, "selftest: split dispatch and
   release at fixture seams, claim longest units first") added
   `SELFTEST_FIRST` and its fatal check; confirm with
   `git log -S'SELFTEST_FIRST=(' -- .agents/harness/selftest.sh`.
2. **Gate** — the c2-run selftest; it passed because its fixture empties
   `SELFTEST_FIRST` (A3). The audit itself recorded the symptom 18 times
   without a route: say in the pull request body why no `defect:` issue
   was filed from those rows.
3. **Route** — both gates are this repo's: fixed in this pull request.

## Where to look

- `.agents/scripts/c2-run.sh:c2_restrict` — the trim.
- `.agents/scripts/c2-run.sh:c2_list` — reads one array from a tree.
- `.agents/harness/selftest.sh:selftest_first_problems` — the fatal check.
- `.agents/harness/selftest.sh:SELFTEST_FIRST=(` — the real list and its comment.
- `.agents/harness/selftest/c2-run.sh:c2r_stems` — the fixture stems.
- `docs/conduct-log.md` — the symptom rows.

## Traps

- Test for a fix must FAIL without it: Acceptance names the command.
- Never skip or weaken a selftest case to get green.
- `docs/conduct-log.md` is the audit's ledger: never edit it here.
