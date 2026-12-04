---
plan: leftover-routes-other-roles
urgency: normal
agent: sonnet
effort: medium
needs: finding-routes-no-body-only
requirement: none
serves: all
issue: 825
scope: .agents/docs/manager-reference.md, .claude/commands/clerk.md, .claude/commands/retro.md
---

## Goal

Maintainer answer on #825 (option 1): plan only the clearest part. Two text
rules, no new gate, no new ledger:

1. A finding that is a correction to a plan the finder may not edit (a
   missing `needs:` edge, two plans claiming the same route) is a leftover
   that must become an open issue, because the issue is how a correction
   reaches the one role allowed to make it (the clerk, `needs:` and `issue:`
   edits, `clerk.md` §3).
2. The rule `finding-routes-no-body-only` sets for a manager (a leftover's
   only record is never a merged pull request body) is extended in words to
   the roles with no workstream file: clerk, retro, surveyor and plan-only
   pull requests. A finding in their body names an open issue or a plan
   beside it.

Left unplanned, by the maintainer's choice: a sightings record for reds,
a human decisions list, checks-not-run admissions, dropped Acceptance
lines, tooling hangs, a gate for other roles' bodies.

## Scope

- `.agents/docs/manager-reference.md` § Lead — add the plan-correction
  case: a `wontfix: a manager edits no other plan` line cites `#<n>`, an
  issue naming the plan and the correction, never `PR body`.
- `.claude/commands/clerk.md` §4 — a finding the clerk or its verifier
  leaves unfixed in the pull request body is stated with an open issue
  number or a plan stem on the same line; `PR body` alone is no route.
- `.claude/commands/retro.md` — the same one-line rule for its pull request.

## Assumptions

- A1: `finding-routes-no-body-only` edits § Lead and manager.md and is
  queued on main — evidence: `docs/plans/finding-routes-no-body-only.md`
  `scope:` — confidence: high
- A2: the clerk may make `needs:` edits only for an issue it reads —
  evidence: `.claude/commands/clerk.md` §3 "AN ANSWER THAT EDITS OTHER
  PLANS", `grep -n 'needs:' .claude/commands/clerk.md` — confidence: medium
- A3: `retro.md` has a pull request body that carries findings — evidence:
  `grep -n -i 'pull request' .claude/commands/retro.md` — confidence: low
  (the build confirms or drops that file from the scope into `## Decisions`)

## Out of scope

- Any change to `joharness.sh` or a selftest: no new gate (maintainer's
  option 1).
- A sightings ledger, a decisions list, checks-not-run, dropped
  Acceptance, tooling hangs: the unplanned shapes of #825.
- Editing `.github`, `joharness.conf`, `.claude/settings.json`.
- `## Issue remainder` is carried: see below.

## Issue remainder

- Sightings record for reds seen once, the human decisions list, and the
  other #825 shapes: the maintainer answered option 1 and left them
  unplanned; a later issue may reopen them with an owner and destination.

## Acceptance

- `grep -n 'plan correction' .agents/docs/manager-reference.md` — at least
  one hit in § Lead.
- `grep -n 'PR body' .claude/commands/clerk.md` — the §4 line says `PR body`
  alone is no route.
- `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — `0 failed`.

## Where to look

- `.agents/docs/manager-reference.md:## Lead` — the route text.
- `.claude/commands/clerk.md:Plans written` — the pull request body rule.

## Traps

- Never edit a core path (`./joharness.sh protocol-paths`).
- Text only: a rule with no gate stays a rule; do not add a check.
