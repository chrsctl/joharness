---
workstream: frontmatter-conflict-markers-red
status: in-progress
branch: claude/frontmatter-conflict-markers-red
pr: none
plan: frontmatter-conflict-markers-red
issue: none
session: https://claude.ai/code/session_01J1YMK6zaekeZN6bQ9oiJaq
agent: sonnet
updated: 2026-12-22
next: Retire, open the pull request, merge
---

## Goal

Graph lint reds node frontmatter carrying conflict markers or a duplicate key.

## Decisions

- A1: confirmed — `joharness.sh:gr_fields` skips a key already read (`if (i in v) continue`).
- A2: confirmed — the plan's awk over the four node directories prints nothing (2026-12-22).

## Rejected

## Review

- r1: research node with a line-1 marker was also warned as a document with no research: key (fixed)
- r2: (verifier) requirement walk and below-line-1 research walk had no test (fixed)
- r3: (verifier) only the `<<<<<<<` form ever red in a case; other forms and CR untested (fixed)
- r4: (verifier) workstream file not updated with the code commit (fixed)
- r5: (verifier) line-1 message claimed one side is taken when nothing is read (fixed)
- r11: (verifier) pass over 7e27c4a5..770df64f: 4 findings (no change)
- r12: (verifier) pass over 770df64f..ae9981be: 3 findings (no change)
- r6: graph.md dropped the grep advice for bodies (fixed)
- r7: `c2-run` red once on this branch from the runner's `status is running` case, outside the diff (wontfix: plan selftest-bgsetup-status-flake)
- r8: (verifier) the "not also a document" case passed without its fix, the fixture was not canonical (fixed)
- r9: (verifier) flake plan claimed it ships to consumers; the selftest does not (fixed)
- r10: (verifier) flake plan named the stub as the status writer (fixed)
- r13: (verifier) pass over ae9981be..85b5f257: 2 findings (no change)
- r14: (verifier) every new case ran as canonical, none asserted the red in a consumer (fixed)
- r15: (verifier) flake plan counted two status writes, there are four (fixed)
- r16: (verifier) pass over 1306c1f6..291bf179: 2 findings (no change)
- r17: (verifier) no case told a red from a warning (fixed)
- r18: (verifier) the canonical refute had no positive case on its output (fixed)
- r19: (verifier) pass over 291bf179..fde533f4: 0 findings (no change)

## Blockers

None.

## Where to look

- `joharness.sh:lint_graph` — walk over node files.
- `.agents/harness/selftest/ci-graph-lint.sh:lint_section` — fixture helpers.
