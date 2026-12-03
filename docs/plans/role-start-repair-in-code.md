---
plan: role-start-repair-in-code
urgency: normal
agent: sonnet
effort: medium
needs: none
requirement: none
serves: all
issue: none
scope: joharness.sh, .agents/harness/selftest/authority.sh, .agents/harness/selftest/role.sh, .claude/commands/clerk.md, .claude/commands/orchestrator.md
---

## Goal

A correctly spawned role session must not stop on start-state facts it can
repair itself. manager.md §0.1 now allows one fetch of the base ref; make the
code do the same for every caller, and make the role prelude unshallow before
`cycle_unreadable` prints STOP.

## Scope

- `joharness.sh:cmd_authority` — bounded fetch of `origin/<base>` into its
  remote ref only (as role prelude step 1), failure leaves the ref as is. Drop
  the duplicate fetch from the prelude.
- `joharness.sh` role prelude — when the clone is shallow after authority,
  one bounded `git fetch --unshallow origin`, re-read, before the role's report.
- `.claude/commands/orchestrator.md` §3 — put `clone_depth: 5000` inline in
  the manager spawn recipe.
- selftests: `authority.sh` case (clean checkout, `origin/main` rewound one
  rule-touching merge, bare `authority` = VERIFIABLE); `role.sh` case
  (`--depth 50` clone, fresh ref, `role clerk` last line `GO`).

## Assumptions

- A1: `cmd_authority` never fetches — evidence: `joharness.sh:6716` — confidence: high
- A2: prelude unshallows only on UNVERIFIED + "shallow clone" — evidence: `joharness.sh:6463` — confidence: high

## Out of scope

- Why the platform seeds a stale ref; an edited-rule checkout must still read NOT VERIFIABLE.

## Acceptance

- `./joharness.sh ci` — `ci: pass`
- `./joharness.sh verify` — `0 failed`
- both new selftest cases fail on `origin/main` and pass on the branch.

## Where to look

- `joharness.sh:cmd_authority`, `joharness.sh:cycle_unreadable`, `.agents/harness/selftest/role.sh`.

## Traps

- A fetch must never move the checkout; no `push -f`.
