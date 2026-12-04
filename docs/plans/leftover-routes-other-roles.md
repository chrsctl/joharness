---
plan: leftover-routes-other-roles
urgency: normal
agent: sonnet
effort: medium
needs: finding-routes-no-body-only
requirement: none
serves: all
issue: 825
scope: .agents/docs/manager-reference.md
---

## Goal

The maintainer answered #825 with option 1: plan only the clearest part, as
two text rules, no new gate, no new ledger. Both go in `manager-reference.md`
§ Lead, the one shared doc every role reads:

1. A finding that is a plan correction (a missing `needs:` edge, two plans
   claiming the same route) for a plan the finder may not edit must become an
   open issue naming the plan and the correction. The issue is how it reaches
   a role allowed to make the edit (the clerk, or retro for a `repair`; both
   edit `needs:`). A manager's `wontfix: a manager edits no other plan` line
   cites that `#<n>`, never `PR body`.
2. The rule `finding-routes-no-body-only` sets for a manager (a leftover's
   only record is never a merged pull request body) holds for clerk, retro,
   surveyor, upstream-report and plan-only pull requests too: a finding left
   in their body names an open issue `#<n>` or a plan stem on the same line.

## Scope

- `.agents/docs/manager-reference.md` § Lead — add both rules, using the
  exact phrase `plan correction` in rule 1 and `PR body alone is no route`
  in rule 2. Edit after `finding-routes-no-body-only` has landed, to agree
  with its wording.

## Assumptions

- A1: `finding-routes-no-body-only` edits § Lead and is queued on main —
  evidence: `docs/plans/finding-routes-no-body-only.md` `scope:` —
  confidence: high
- A2: the clerk and retro may edit `needs:` of open plans — evidence:
  `grep -n 'needs:' .claude/commands/clerk.md .claude/commands/retro.md` —
  confidence: high
- A3: `.claude/commands/clerk.md` has 113 bytes of reading budget left —
  evidence: `.agents/harness/selftest/reading-budget.sh` `rb_bound clerk.md`
  against `wc -c` — confidence: high; so the rule stays in
  `manager-reference.md`, not in the command files.

## Out of scope

- `joharness.sh`, any selftest, `.claude/commands/*.md`: no gate, and the
  command files are at their reading budget.
- The other #825 shapes (a sightings record for reds, a human decisions list,
  checks not run, dropped Acceptance lines, tooling hangs): the maintainer
  chose option 1 and declined them, so nothing here is left for a human to
  answer; a new issue can reopen any of them.
- `.github`, `joharness.conf`, `.claude/settings.json`.

## Acceptance

- `git diff origin/main -- .agents/docs/manager-reference.md | grep -c '^+.*plan correction'`
  — at least 1 (0 before the build).
- `git diff origin/main -- .agents/docs/manager-reference.md | grep -c '^+.*PR body alone is no route'`
  — at least 1 (0 before the build).
- `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — `0 failed`.

## Where to look

- `.agents/docs/manager-reference.md:## Lead` — the route text.

## Traps

- Never edit a core path (`./joharness.sh protocol-paths`).
- Text only: add no check; stay inside `manager-reference.md`.
