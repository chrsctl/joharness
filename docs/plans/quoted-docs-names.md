---
plan: quoted-docs-names
urgency: normal
agent: sonnet
effort: high
needs: none
requirement: none
serves: all
issue: 1047
scope: shared:joharness.sh, .agents/harness/queue-context.sh, .agents/harness/handover-context.sh, .agents/harness/handover-guard.sh, shared:.agents/harness/selftest/ci-graph-lint.sh, .agents/harness/selftest/queue-context.sh, .agents/harness/selftest/handover-context.sh
---

## Goal

A file under `docs/` must not vanish from the name readers because git quotes
its name (issue 1047).

## Scope

- `joharness.sh:cmd_ci` — new red: a tracked `*.md` under `docs/handover/`,
  `docs/plans/`, `docs/research/` or `docs/product/` whose name git still
  quotes with `core.quotePath=false` (`"`, backslash, tab, newline, other
  control character). The message names the file and says to rename it.
- `joharness.sh`, `.agents/harness/queue-context.sh`,
  `.agents/harness/handover-context.sh`,
  `.agents/harness/handover-guard.sh` — set `core.quotePath=false` once for
  every git call the script makes, by appending one entry to the
  `GIT_CONFIG_COUNT` / `GIT_CONFIG_KEY_<n>` / `GIT_CONFIG_VALUE_<n>`
  environment. Keep entries the caller already set.
- The three selftest files in `scope:` — the cases under Acceptance.

## Assumptions

- A1: `docs/handover/a"b.md` or a name holding a tab, `status: done`, pushed:
  `finish` prints no `ADDS` line — evidence: scratch repo, origin/main
  1aba2732 (2026-12-24) — confidence: high
- A2: `café.md` is already listed by `finish` there (`joharness.sh:fin_docs_at`)
  — evidence: same repo, prints `ADDS     docs/handover/café.md` —
  confidence: high
- A3: other listings pass no `core.quotePath=false`, so they drop a non-ASCII
  name — evidence: `.agents/harness/handover-context.sh:files_at`,
  `.agents/harness/queue-context.sh` `git ls-tree` calls; read, not run —
  confidence: medium

## Out of scope

- Reading a quoted name (`-z` listings): the name is refused instead.
- Removing the `-c core.quotePath=false` flags already in place.
- Names outside the four `docs/` folders.

## Acceptance

- New selftest case: a tracked `docs/handover/a"b.md` — `ci` fails and names
  it. FAILS without the fix.
- New selftest case: the same for a plan file whose name holds a tab.
- New selftest case: `docs/handover/café.md` on an unmerged branch is listed
  by `handover-context.sh`. FAILS without the fix.
- New selftest case: `docs/plans/café.md` on the base branch is listed by
  `queue-context.sh`. FAILS without the fix.
- `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — 0 failed. All four scripts ship to consumers: a
  consumer runs `./joharness.sh ci` and gets the new red.

## Escape

- Entry, Gate, Route: answer in the pull request body, each with its command.

## Where to look

- `joharness.sh:gr_docs` — keeps only names ending `.md`, so `b.md"` is lost.
- `joharness.sh:cmd_ci` — where the lint stages run.
- `.agents/harness/handover-context.sh:files_at` — listing without the flag.
- `.agents/harness/queue-context.sh:ls-tree` — the queue's listings.

## Traps

- A test for a fix must FAIL without it.
- NEVER skip, disable or quarantine a test to get green.
- Plans `repass-after-main-merge`, `merge-commit-finding-reads` and
  `branch-own-record-pick` also edit `joharness.sh`: a reconcile merge is
  expected.
