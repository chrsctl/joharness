---
plan: scoped-green-certifies-branch
urgency: urgent
agent: opus
effort: xhigh
needs: none
requirement: none
issue: none
scope: shared:joharness.sh, shared:.agents/harness/selftest/checks.sh, .agents/docs/consumer-repos.md, shared:.agents/docs/manager-reference.md
---

## Goal

A consumer's `local-check` may run only the suites the branch's own paths feed.
That green writes no certificate, so every later base merge repeats all of those
suites, even when the base changed nothing the branch touches; a branch with a
full green gets a `CATCH-UP` there. On chrsctl/gx, 104 merges of `main` into
branches landed 2026-12-21 to 2026-12-22 (script over `git rev-list --merges`,
merge-base diffs, gx's own `scope.py` mapping, 2026-12-22; shapes, not `finish`
logs): 47 meant heavy suites or a full run again, 23 of them on such scoped
branches, and in 22 of those 23 no path feeding a heavy suite had changed on
both sides. Since 2026-12-14, 104 merges fell on scoped branches; in 97 no such
path had. Let a green that covers everything the branch feeds root the finish
loop. Loosens the merge gate; the human approved the direction in session on
2026-12-22, recorded on pull request 928.

## Scope

- `joharness.sh`
  - The marker `JOHARNESS_LOCAL_CHECK_SCOPED` may hold content. The two lines
    `covers=branch` and `scope=<text>` (text non-empty, printable ASCII, one line) =
    "this run ran every suite fed by the paths this branch changed since its
    merge base". `<text>` names the suites that run chose, every one, in a fixed
    order, and nothing else: no path, no count, no sha. The file must equal
    those two lines, each ended by one newline, byte for byte (`cmp` against
    the rebuilt lines; `$(cat)` hides NUL and trailing newlines); anything else (empty, no final
    newline, an extra line, CR, NUL) = today's meaning, certifies nothing. Read
    before the marker is removed.
  - A green with that marker writes the certificate, with the same two lines
    added, only on a full-run lap: not a `CATCH-UP`, not a `RETEST`, not handed
    resumed greens. The conditions a full green meets today (pinned head,
    pinned tip, removed on an unmeasured end) all stay.
  - New consumer call: `bash local-check --scope` prints the same one-line
    `<text>` for HEAD as it stands, exits 0, runs no suite. Its environment has
    every hand-off variable unset, the marker's too (`env -u`, as
    `checks_local_check`); stdout and stderr are both read, so a warning = full
    run. A consumer answers `--scope` before it writes the marker. Before `finish`
    carries (`CATCH-UP`) or narrows (`RETEST`) from a certificate holding
    `covers=branch`, it runs that on HEAD, bounded at 60 s or the
    `JOHARNESS_LOCAL_CHECK_MINUTES` bound when that is shorter (the selftest's
    seam; no new knob). Compared with `cmp` against `<text>` plus one newline. Not equal to the
    certificate's `scope=`, non-zero, empty, more than one line or timed out =
    full run, reason `the suites this branch feeds changed since, or could not
    be read`. Why: the base may change the path-to-suite mapping without
    touching `local-check`; on chrsctl/gx merge 2333488e it changed `scope.py`
    and `crm-all.sh`, and one path set went from 1 suite to 9. A `CATCH-UP`
    never starts the check, so only the harness can ask. The refusal comes before
    any retest state is set: `checks_local_check` keys on `CHECKS_RETEST_FROM`.
  - A certificate without `covers=` never makes that call. The probe behind
    `IN REACH` does not either (the merge is not made yet), so `IN REACH` can
    still end in a full run.
  - Otherwise `checks_catch_up` treats it as any certificate: same refusals,
    bound and retest set. Its `CATCH-UP` and `RETEST` lines, and `IN REACH`,
    name it: `certified <sha9> (branch's suites)`; the `full run` line stays as it is.
  - A green scoped `RETEST` keeps the certificate byte for byte; an unscoped
    green replaces it with a full one.
  - Printed text: `checks_local_check` says `pass, SCOPED — covers this branch`
    for that marker on a full-run lap, and today's `certifies nothing` on a
    `RETEST` or a resumed run. `checks_gate` prints `certified for a later
    CATCH-UP or RETEST` for every certificate written, full or not, after
    `checks_level_end` left it standing. A `RETEST` is the gate's class
    (`cu` 2), also when its path file could not be written.
  - Text that becomes false is corrected: the `KNOBS` rows of
    `JOHARNESS_LOCAL_CHECK_SCOPED` and `JOHARNESS_CATCHUP_COMMITS`,
    `CHECKS_REACH_WHY`'s `no certificate: only a full green`,
    `checks_outrun`'s `(CATCH-UP or RETEST, not the full run)`, the comments.
- `.agents/docs/consumer-repos.md` — the marker's content and `--scope` join the
  contract. Corrected: "A scoped green certifies nothing", "each one measures
  from a full run", "its green certifies nothing", "a full green starts a new
  chain", "a chain of scoped runs would stand on no full run", "A full local green certifies", "so the next behind head runs
  `local-check` again", step 1's "runs `finish` in full". "The cost,
  named" gains: under `covers=branch` the suites the branch does not feed were
  never run on its head. Also `IN REACH` "would not refuse", "so a scoping
  consumer still reaches STARVED", and the refusals list of step 3.
- `.agents/docs/manager-reference.md` — § Starved: after `IN REACH` the next lap
  is a `CATCH-UP` or `RETEST`, or a full run when the branch's suites changed.
- `.agents/harness/selftest/checks.sh` — the cases under Acceptance.

## Decision

A branch past the bound roots again on another `covers=branch` green, so no
full run may ever stand under it. Accepted: each root re-runs everything the
branch feeds on the merged tree, as every lap does today. Retests and resumed
runs never root. The doc says so.

`IN REACH` cannot see a changed scope, so such a lap is a full run STARVED does
not count. Accepted: it repeats only while the base changes this branch's suites
on every lap, and each green roots anew. The doc says so.

## Assumptions

- A1: the code refuses a certificate to any scoped green so that scoped runs do
  not chain with no full run under them (§ Decision answers it) — evidence:
  `joharness.sh:checks_gate` — confidence: high
- A2: the marker's content is ignored today, so a consumer writing it before
  its sync changes nothing — evidence: `joharness.sh:checks_local_check` —
  confidence: high
- A3: an own commit after the certificate cannot ride it: a path either side
  changed is `resolved` and retested, any other is `stray`, base unmoved is the
  full run — evidence: `joharness.sh:checks_catch_up` — confidence: high
- A4: dispatch and STARVED read only the printed `OUTRUN` / `IN REACH`; more
  laps now print `IN REACH`, wrong only for a changed scope (§ Decision) — evidence:
  `joharness.sh:checks_outrun` — confidence: medium

## Out of scope

- Any consumer's `local-check`. gx gains nothing until its own pull request
  writes the marker in `scope.py`'s `branch` mode (never `retest`), answers
  `--scope`, and corrects its `certifies nothing` texts, after the sync.
- Certifying a scoped `RETEST` or a resumed green: a chain of partial runs
  would stand on nothing.
- Raising `JOHARNESS_CATCHUP_COMMITS`; what a `RETEST` re-runs
  (`retest-reader-shadow`).

## Acceptance

- `.agents/harness/selftest.sh` — exit 0, `0 failed` on its count line, with
  new cases in `checks.sh`:
  - the marker, green: the certificate holds both lines and the verdict says so;
    base then moves on a disjoint path, merged in: `CATCH-UP` naming `(branch's
    suites)`, `local-check` not run beyond `--scope`, certificate unchanged;
  - same, but the base changed a file that `--scope` reads, not `local-check`,
    disjoint from the branch: full run, no `CATCH-UP`. Also with `--scope`
    failing, empty, two lines, and past its bound;
  - same scope change with a path changed on both sides: full run, not `RETEST`;
    `JOHARNESS_RETEST_PATHS` unset in the check, the old certificate gone, the
    new one holding the new `scope=`;
  - `--scope` sees no hand-off variable, though the caller exported each;
  - a path changed on both sides: `RETEST` with it in `JOHARNESS_RETEST_PATHS`;
    its scoped green leaves the certificate as it was, even when that run wrote
    the marker again;
  - base changed `local-check`; bound passed; own commit adding a new path: full
    run. Each first asserts the certificate holds `covers=branch`, then the
    line `full run     certified <sha9> found, no catch-up: <reason>`;
  - no certificate for: an empty marker, `covers=other`, a missing `scope=`, a
    third line, a trailing blank line, no final newline, CR, NUL; a resumed run; a red run; HEAD committed
    mid-run; an end fetch that failed (exit 75);
  - a certificate without `covers=`: `--scope` is never called;
  - an unscoped green after it: certificate without `covers=`.
- The `CATCH-UP` and `RETEST` cases are red with the `joharness.sh` change
  reverted; the scope-changed, resumed, `RETEST` and odd-marker cases are each
  red with their own guard removed: edit a scratch copy of the checkout, run its
  `.agents/harness/selftest.sh`, read the `FAIL` lines naming those cases.
- The existing `scoped:`, `retest:` and `resume:` cases pass unchanged.
- Consumer check (SHIPS): in a consumer synced to the merged head,
  `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh ci` — `ci: pass`; `./joharness.sh verify` — 0 failed. Any other
  last line, or a non-zero exit, is red.

## Where to look

- `joharness.sh:checks_local_check` — the marker, its removal, `CHECKS_SCOPED`.
- `joharness.sh:checks_gate` — where the certificate is written.
- `joharness.sh:checks_catch_up` — who reads it.
- `.agents/docs/consumer-repos.md:The finish loop` — the protocol.
- `.agents/harness/selftest/checks.sh:ks_scoped` — the scoped fixtures.

## Traps

- This is the merge gate. Fail closed: unreadable or odd marker content = no
  certificate.
- `consumer-repos.md` is byte-bound (27474 of 27484 on 2026-12-21, plan
  `retest-reader-shadow`): cut the "Why" history of the passages this plan
  rewrites to make room; never raise the bound.
- `local-check --scope` runs the consumer's code from HEAD: bounded, output
  compared as data, never a `printf` format.
- `retest-reader-shadow` and other queued plans edit `joharness.sh`: merge the
  base before finish. If that plan lands first, its unit names stay beside this
  certificate too.
