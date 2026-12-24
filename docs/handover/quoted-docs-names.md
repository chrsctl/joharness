---
workstream: quoted-docs-names
status: in-progress
branch: manage/quoted-docs-names
pr: none
plan: quoted-docs-names
issue: 1047
session: https://claude.ai/code/session_01J1YMK3Q1BwF36WqPiBY4N4
agent: sonnet
updated: 2026-12-24
next: Retire, run finish, open and merge the PR
---

## Goal

A file under `docs/` must not vanish from the name readers because git quotes
its name (issue 1047).

## Decisions

- A1: confirmed — `gr_docs` keeps `*.md` only and git quotes `a"b.md`; the new ci case is red without the stage.
- A2: confirmed — `joharness.sh:fin_docs_at` passes `core.quotePath=false`.
- A3: confirmed — verifier: the old hooks drop `café.md` and block on `é.md`.

- Built without workers: one small change over shared files, so sub-tasks would be sequential.
- ci at head cb765859: 5980 passed, 0 failed; earlier at 706b32de: 5947 passed, 0 failed (JOHARNESS_SELFTEST=always ./joharness.sh ci, 2026-12-24).

## Rejected

## Review

- r1: (verifier) and /code-review: handover-context.sh printed bidi and C1 bytes of a rival file name raw (fixed: `show_safe` in handover-context.sh and queue-context.sh, a case each; joharness.sh listings in #1053)
- r6: (verifier) the r1 re-run wrapper in queue-context.sh exited 0 on a failed run, so dispatch read DRAINED (fixed: PIPESTATUS, case added)
- r7: (verifier) a bidi name lists with `?`, a path no reader can open (wontfix: the name was dropped whole before this branch; noted on #1053)
- r8: (verifier) joharness.sh listings print bidi and C1 raw (wontfix: outside this item's scope, filed #1053)
- r9: (verifier) only U+202E has a case (no change)
- r2: /code-review: release and dispatch rows strip non-ASCII from a path, `tr -cd` (wontfix: outside this item's scope, filed #1053)
- r3: /code-review: git before 2.31 ignores GIT_CONFIG_COUNT (wontfix: the plan names that mechanism; older git behaves as before, noted on #1053)
- r4: /code-review: retro candidate readers skip non-ASCII names (wontfix: pre-existing, filed #1053)
- r5: /code-review: a non-UTF-8 name can still drop from a grep (wontfix: pre-existing, filed #1053)
- r10: (verifier) pass over 7e2ca88f..cb765859: 1 finding, a stale `next:` line (no change)

## Blockers

None.
