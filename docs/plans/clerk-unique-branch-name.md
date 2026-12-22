---
plan: clerk-unique-branch-name
urgency: normal
agent: sonnet
effort: medium
needs: clerk-twin-ends-itself
requirement: none
issue: 907
scope: shared:joharness.sh, shared:.claude/commands/clerk.md, shared:.agents/harness/selftest/role.sh, shared:.agents/harness/selftest/reading-budget.sh
---

## Goal

Two clerk passes can own one branch name (issue 907, finding 4): the name is
`clerk-<date>` plus the first `-b`, `-c` no ref holds, so a name whose branch
was deleted, or that a second pass has not pushed yet, is taken again. A
pass's name must be its own.

## Scope

- `joharness.sh` `cmd_role`, step (5) — role clerk's name is
  `clerk-<UTC date>-<HHMMSS>-<suffix>`, the suffix differing between two
  processes started in the same second (`$$` with `$RANDOM`; digits only).
  `role_free_name` still applies. Scout's name is unchanged.
- `.claude/commands/clerk.md` §0 — say the new shape, drop `-b`, `-c`.
- `.claude/commands/clerk.md` §1 and §4 — today two passes cut before either
  pushed hold one name, and the second push is refused. Unique names remove
  that guard: the later cut that pushes FIRST reads `GO`, then the earlier
  cut pushes and reads `GO` too. So, once the branch is pushed (never before:
  `--twin` on an unpushed branch reads `STOP: TWIN no row of yours`): run
  `--twin` again before the next verdict comment and before the pull request. After merging `origin/main`
  in, drop any plan of yours whose issue a plan there already names.
- `.agents/harness/selftest/role.sh` — the clerk cases expect the exact name
  `clerk-<date>`: capture the name from the `GO` line instead. New case: two
  clones run `role clerk --ordered`, neither pushes, the two names differ.
  Second new case: the later name pushes and reads `GO`, then the earlier
  pushes and reads `GO`; `--twin` run again on the later reads `STOP: TWIN`.
- `.agents/harness/selftest/reading-budget.sh` — only if `clerk.md` passes
  its bound.

## Assumptions

- A1: `role_free_name` checks only refs present now — evidence:
  `joharness.sh:role_free_name` — confidence: high
- A2: every reader matches `clerk-[0-9]*`, which the new shape still matches
  (`clerk_walk`, `clerk_landed`, `clerk_last_read`, `scout_branches`) —
  evidence: `git grep -n 'clerk-\[0-9\]' joharness.sh` — confidence: high
- A3: the twin check orders by name, so the earlier cut sorts first —
  evidence: `joharness.sh:role_twin_run` — confidence: high

## Out of scope

- Who deleted the branch in the reported case: issue 907 says nobody checked.
- Retro, audit and scout branch names.

## Acceptance

- `./joharness.sh ci` — `ci: pass`; the two-clones case fails with
  `joharness.sh` as on `origin/main`.
- `./joharness.sh verify` — `0 failed`.
- Consumer check (ships): `./joharness.sh role clerk --ordered` in a consumer
  ends `GO clerk-<date>-<HHMMSS>-<digits>`.

## Where to look

- `joharness.sh:cmd_role` — `name="${role}-${today}"`.
- `joharness.sh:retro_branch_name` — the same idea, to the minute.

## Traps

- NEVER `checkout -B` over a pushed branch.
- `clerk.md` and `role.sh` are also edited by `clerk-twin-ends-itself` and
  `clerk-twin-by-issue`.
