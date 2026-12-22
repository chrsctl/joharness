---
plan: scoped-green-certifies-branch
urgency: urgent
agent: opus
effort: high
needs: none
requirement: none
issue: none
scope: shared:joharness.sh, shared:.agents/harness/selftest/checks.sh, .agents/docs/consumer-repos.md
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
both sides. Since 2026-12-14: 97 of 104 such merges. Let a green that covers
everything the branch feeds root the finish loop. Loosens the merge gate; the
human approved the direction in session on 2026-12-22.

## Scope

- `joharness.sh`
  - The marker `JOHARNESS_LOCAL_CHECK_SCOPED` may hold content. Exactly one
    line `covers=branch` = "this run ran every suite the paths this branch
    changed since its merge base feed". Empty or anything else = today's
    meaning, certifies nothing. Read before the marker is removed.
  - A green with `covers=branch` writes the certificate, with a third line
    `covers=branch`, only when the run was a full-run lap: not a `CATCH-UP`,
    not a `RETEST`, not handed resumed greens. The conditions a full green
    meets today (pinned head, pinned tip) all stay.
  - `checks_catch_up` treats it as any certificate: same refusals, same bound,
    same retest set. Its `CATCH-UP` and `RETEST` lines name it: `certified
    <sha9> (branch's suites)`.
  - A green scoped `RETEST` keeps the certificate as today, `covers=` line
    included; an unscoped green replaces it with a full one.
  - The verdict line of such a green says `SCOPED, covers this branch: certified
    for a later CATCH-UP or RETEST`, never `certifies nothing`.
  - The `KNOBS` text of `JOHARNESS_LOCAL_CHECK_SCOPED` and the comments saying
    a scoped green never certifies are corrected.
- `.agents/docs/consumer-repos.md` — "A scoped green certifies nothing" becomes
  the new contract; "The cost, named" gains one clause: under a `covers=branch`
  certificate the suites the branch does not feed were never run on its head.
- `.agents/harness/selftest/checks.sh` — the cases under Acceptance.

## Assumptions

- A1: a scoped green writes no certificate because the harness cannot tell a
  branch-wide scope from a partial one — evidence: `joharness.sh:checks_gate` —
  confidence: high
- A2: the marker's content is ignored today, so a consumer writing it before
  its sync changes nothing — evidence: `joharness.sh:checks_local_check` —
  confidence: high
- A3: an own commit after the certificate cannot ride it: a path either side
  changed is `resolved` and retested, any other is `stray`, base unmoved is the
  full run — evidence: `joharness.sh:checks_catch_up` — confidence: high
- A4: dispatch and STARVED read only the printed `OUTRUN` / `IN REACH`; more
  laps now print `IN REACH`, which is right — evidence:
  `joharness.sh:checks_outrun` — confidence: medium

## Out of scope

- Any consumer's `local-check`: gx's `tools/localcheck/scope.py` writes
  `covers=branch` in its `branch` mode in its own pull request, after the sync.
  Never in its `retest` mode.
- Certifying a scoped `RETEST` or a resumed green: a chain of partial runs
  would stand on nothing.
- Raising `JOHARNESS_CATCHUP_COMMITS`; what a `RETEST` re-runs
  (`retest-reader-shadow`).

## Acceptance

- `.agents/harness/selftest.sh` — exit 0, `0 failed` on its count line, with
  new cases in `checks.sh`:
  - marker `covers=branch`, green: certificate holds `covers=branch`; base then
    moves on a disjoint path, merged in: `CATCH-UP`, `local-check` not run;
  - same certificate, a path changed on both sides: `RETEST` with that path in
    `JOHARNESS_RETEST_PATHS`; its scoped green leaves the certificate as it was,
    even when that run also wrote `covers=branch`;
  - same certificate, base changed `local-check`, or the bound passed: full run;
  - own commit adding a new path after it, base moved and merged: full run;
  - empty marker, `covers=other`, and `covers=branch` plus a second line: no
    certificate;
  - `covers=branch` on a resumed run, and on a red run: no certificate;
  - an unscoped green after it: certificate without a `covers=` line.
- The first two cases are red with the `joharness.sh` change reverted.
- The existing `scoped:`, `retest:` and `resume:` cases pass unchanged.
- Consumer check (SHIPS): in a consumer synced to the merged head,
  `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh ci` — `ci: pass`; `./joharness.sh verify` — 0 failed.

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
  `retest-reader-shadow`): replace text, do not add.
- `retest-reader-shadow` and other queued plans edit `joharness.sh`: merge the
  base before finish. If that plan lands first, its unit names stay beside this
  certificate too.
