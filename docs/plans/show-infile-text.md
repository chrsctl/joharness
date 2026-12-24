---
plan: show-infile-text
urgency: normal
agent: sonnet
effort: high
needs: none
requirement: none
serves: all
issue: 1041
scope: shared:joharness.sh, shared:.agents/harness/selftest/fast-lane.sh, shared:.agents/harness/selftest/ci-promote.sh
---

## Goal

No ESC, C1 or bidi byte from inside a workstream file, or from its name, may
reach the terminal through the finding lints, `review` or `finish` (issue 1041).

## Scope

- `joharness.sh:lint_finding_ids`, `joharness.sh:lint_finding_markers`,
  `joharness.sh:lint_finding_routes` — print finding text through
  `fast_lane_show`.
- `joharness.sh:review_report` — the `pr`/`status` edge lines;
  `joharness.sh:review_repass_owed` — the ids and the range it prints.
- `joharness.sh:fin_promote` — workstream file names.
- `.agents/harness/selftest/fast-lane.sh`,
  `.agents/harness/selftest/ci-promote.sh` — one case per surface.

## Assumptions

- A1: the three lints print `$text` raw — evidence:
  `joharness.sh:lint_finding_ids` (`printf '    %s\n' "$text"`), same in the
  other two — confidence: high
- A2: `pr:` reaches `review`'s edge lines raw through
  `joharness.sh:review_at_edge`; the range through `review_repass_owed` —
  evidence: code read, not run — confidence: medium
- A3: `fin_promote` prints `$files` raw — evidence:
  `joharness.sh:fin_promote` (`printf '  %s.\n' "$files"`) — confidence: high

## Out of scope

- Which characters `fast_lane_show` replaces: unchanged.
- Readers other than those named (issue 1041 names these).

## Acceptance

- New selftest cases: a finding and a `pr:` value holding U+202E and U+009B —
  `finding ids`, `finding verdicts`, `finding routes` and `review` print
  neither. FAILS without the fix.
- New selftest case: a re-pass range holding U+202E — `review` does not print
  it. FAILS without the fix.
- New selftest case: a workstream name holding U+202E — `promotion before
  retire` does not print it. FAILS without the fix.
- `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — 0 failed. `joharness.sh` ships to consumers.

## Where to look

- `joharness.sh:fast_lane_show`.
- `.agents/harness/selftest/fast-lane.sh` — the `bidi` cases (issue 1021).

## Traps

- A test for a fix must FAIL without it.
- NEVER skip, disable or quarantine a test to get green.
- Truncation cuts at a space; guard after cutting, or a multibyte character splits.
