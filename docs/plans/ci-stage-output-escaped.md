---
plan: ci-stage-output-escaped
urgency: normal
agent: sonnet
effort: medium
needs: graph-lint-output-escaped
requirement: none
serves: all
issue: 1056
scope: shared:joharness.sh, shared:.agents/harness/selftest/broken-windows.sh, shared:.agents/harness/selftest/ci-churn.sh, shared:.agents/harness/selftest/retro.sh, shared:.agents/harness/selftest/ci-graph-lint.sh, shared:.agents/harness/selftest/review.sh
---

## Goal

The `ci` stages broken windows, churn and retro reads must not print a file
name or ledger cell holding bidi or C1 bytes raw, and a dangling symlink node
under `docs/` must not put its raw name in a shell or awk error of graph lint,
plans on this branch or review (issue 1056). A local-mode `finish` runs `ci`, so the merge
gate prints them too.

## Scope

- `joharness.sh:ci_broken_windows` — print each hit line through
  `fast_lane_show`, one call a line. `joharness.sh:bw_hits` keeps raw paths:
  the waiver match compares them.
- `joharness.sh:ci_churn` — print `churn_f` through `fast_lane_show` on every
  line that prints it, the `counted from research record` line included.
- `joharness.sh:lint_retro_reads` — print the session and outcome cells through
  `fast_lane_show`. Compare and match the raw values.
- `joharness.sh:lint_graph` (the handover, plans, research and product loops),
  `joharness.sh:lint_plans_in_diff`, `joharness.sh:review_report` — a
  `docs/` node that cannot be opened (dangling symlink) causes no bash or awk
  error: every read of it gets empty input. Exit status and the other lines
  stay as today. `lint_graph` also opens the node inside
  `joharness.sh:lint_anchors` (the two `awk: cannot open` lines): guard there
  or in the loop, not in `section_paths`, which `curate` also calls. A
  `2>/dev/null` written after a `<` redirect hides nothing: the shell opens the
  input first.
- The selftest files in `scope:` — the cases under Acceptance.

## Assumptions

- A1: a file name holding U+202E reaches the broken windows and churn lines
  raw; ledger cells reach the retro reads lines raw — evidence: scratch clone
  of origin/main a867efb5, `./joharness.sh ci -v` (2026-12-24) — confidence:
  high
- A2: there, a dangling `docs/handover/` symlink named with U+009B gives raw
  `No such file or directory` and `awk: cannot open` lines in graph lint and
  review — evidence: the same run — confidence: high
- A4: a dangling `docs/plans/` symlink named with U+009B gives the same raw
  errors in graph lint and in plans on this branch — evidence: verifier scratch
  clone of a867efb5, `ci -v` (2026-12-24) — confidence: high. The research and
  product loops: read, not run — confidence: medium
- A3: plan `graph-lint-output-escaped` escapes the `warn` line for that name,
  so only the shell and awk errors remain in graph lint — evidence:
  `joharness.sh:lint_warn`, that plan's Scope — confidence: high

## Out of scope

- `lint_red`, `lint_warn`, and the plan stems and `scope:` text printed by
  `plans on this branch` and `ship scope`: plan `graph-lint-output-escaped`.
- `fast_lane_show`'s character set.
- A filter over all of `run_check`'s output: it also carries newlines and the
  selftest's own text.
- Whether a dangling symlink should red `ci`: not asked.

## Acceptance

Run each case's `ci` with `-v`: a passing section prints only then. Each case
asserts that its section printed (a `?` or the named line) before it asserts
the bytes are absent. Build symlink fixtures as
`.agents/harness/selftest/fast-lane.sh` does (`ln -s` else `skip`).

- New selftest case in `broken-windows.sh`: a committed name holding U+202E
  with an added skip marker — the section holds no U+202E bytes and shows `?`.
  FAILS without the fix.
- New selftest cases in `ci-churn.sh`: such a name on each of the three lines
  that print it (`touched in` past the threshold, `rewritten in` past the
  ceiling, `counted from research record` after a `Churn-research` trailer) —
  the same. Each FAILS without the fix.
- New selftest case in `retro.sh`: an added ledger row with no read count whose
  session and outcome hold U+202E — the same. FAILS without the fix.
- New selftest case in `ci-graph-lint.sh`: committed dangling symlinks named
  with U+009B under `docs/handover/`, `docs/plans/`, `docs/research/` and
  `docs/product/` — the graph lint and plans on this branch sections show
  `?.md`, and hold no raw U+009B bytes and no `No such file`. FAILS without
  the fix.
- New selftest case in `review.sh`: the handover symlink, review section under
  `JOHARNESS_REVIEW=on` — the same. FAILS without the fix.
- `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — 0 failed. `joharness.sh` ships: a consumer runs
  `./joharness.sh ci` and sees `?` for such bytes.

## Escape

- Entry, Gate, Route: answer in the pull request body, each with its command.

## Where to look

- `joharness.sh:fast_lane_show` — the guard.
- `joharness.sh:ci_broken_windows` — where hits print.
- `joharness.sh:ci_churn` — the lines naming the file.
- `joharness.sh:lint_retro_reads` — the `bad` row print.
- `joharness.sh:lint_graph` — the `lint_nodes docs/handover` loop.
- `joharness.sh:review_report` — `review_marks <` over the node (its `cat` is
  already silent).
- `joharness.sh:lint_anchors`, `joharness.sh:lint_plans_in_diff` — further
  opens of a node.

## Traps

- A test for a fix must FAIL without it.
- NEVER skip, disable or quarantine a test to get green.
- Plans `graph-lint-output-escaped` and `docs-names-non-ascii` also edit
  `joharness.sh` and `ci-graph-lint.sh`; `docs-names-non-ascii` also edits
  `retro.sh`; `repass-after-main-merge`, `merge-commit-finding-reads` and
  `branch-own-record-pick` also edit `joharness.sh` and `review.sh`: a
  reconcile merge is expected.
