---
workstream: finding-routes-no-body-only
status: in-progress
branch: finding-routes-no-body-only
pr: none
plan: finding-routes-no-body-only
issue: 826
session: https://claude.ai/code/session_01J1YMK3XGFKK58uBEeaMk9U
agent: opus
updated: 2026-12-04
next: ci, verify, finish here; then retire, PR (Refs #826), merge; after merge sync to chrsctl/gx as its own PR (maintainer's order)
---

## Goal

Maintainer: "we don't want to lose anything". A leftover must end in an
issue or a plan, never only in a pull request body. Maintainer then ordered,
in this session: fold issue #826's open points into the plan, build it here,
use opus.

## Decisions

- Built in the session that wrote the plan, on the maintainer's order; tier raised sonnet → opus on the same order (escalation, never a downgrade). The session runs at fable: every edit to non-plan files is an opus worker's, this session manages.

- Issue #826's eight points folded into this plan on the maintainer's order, though curate would propose a split; `issue: 826`; the pull request says `Refs #826`, never `Closes`: the three tooling reports and r7 stay open on it.
- Points with no mechanical gate (other roles' bodies, closed-issue routes, unrun checks, human flags, tooling notes) are text in `.agents/docs/leftover.md` plus one Loop line: git holds no pull request body.
- Sightings count is 3, hardcoded in text: a knob would add a core-adjacent conf surface for a number nobody has measured.
- A1–A8 of the plan: confirmed — the worker opened each anchor; A6/A8 byte counts re-measured (`wc -c`: manager.md 10277 after, AGENTS.md 7018, clerk.md 15810).
- No glossary row: the `Not this` column bans phrases, and every ban that would separate the two meanings of `leftover` hits wording dispatch already prints; a row banning an unused phrase would only red a later writer.
- `fr_cites_ledger` requires a blob, not any object: `cat-file -e` passes a directory, so `ledger docs` would route.
- Fails without the fix, measured by the worker 2026-12-04 with the base's joharness.sh swapped in: `4625 passed, 18 failed`, among them routesbody r1, r2, r3, r4, r11, r13, r15; with the build: `4643 passed, 0 failed, 1 skipped`.
- Red lines of that run (base joharness.sh, `.agents/harness/selftest.sh`, 2026-12-04; 18 failed in both the worker's and the verifier's run, passed 4625 and 4623): `FAIL routesbody r1: a wontfix in-item worded, cited PR body, is unrouted`, `FAIL routesbody r2: a no change verdict cited PR body is unrouted`, `FAIL routesbody r3: so is one capitalised, the body spelled out`, `FAIL routesbody r4: a plan in HEAD's tree routes it`, `FAIL routesbody r11: a defect not filed, cited PR body, routes nothing`, `FAIL routesbody r13: a dropped Acceptance line is a leftover`, `FAIL routesbody r15: a ledger file in HEAD's tree routes it`. Round 1's fixes against 105e856e's joharness.sh: `FAIL routesbody r18`, `FAIL routesbody r19` (r17 was removed with its trigger, r11). Round 2's against 4e037265's: `FAIL routesbody r21: a ledger file name at the root routes it`, `4645 passed, 2 failed` (worker and verifier, same result).
- r4's fix undone by r11 = the churn rule's research step, done by measurement instead of a second patch: the verifier ran history through the trigger and the false-red rate decided. A `fixed` line stays unjudged; the rule for it is text (`leftover.md`: route first).
- For the human: the ledger route trusts a file NAME (ledger, finding, divergen). A repository whose ledger is named otherwise renames it or uses the leftover issue. A conf knob naming the ledger would be exact; the conf is a core path, so it is not built here.
- Round 3's fixes, the worker's runs 2026-12-04: against dfb0a69d's joharness.sh `FAIL routesbody r24: a ledger this branch adds is no route`; with a `fixed)` case put back `FAIL routesbody r23: a fixed line naming the body is not judged`; build: `4649 passed, 0 failed, 1 skipped`.

## Rejected

- Fast lane: five paths, bound is three.

## Review

- r1: plan-checker round 3 (plan-checker): manager.md pointer form, Goal vs #826 scope, kept needle, workaround-as-fix rule, `leftover` term clash, seven not four base-fail cases, failure shapes (fixed in docs/plans/finding-routes-no-body-only.md)
- r2: SHIPS acceptance item is not runnable in this checkout (plan-checker) (no change: plans.md, Does this plan reach consumers, requires a consumer-side check; the sync to the consumer runs it)
- r3: `ledger <path>` accepts any blob in HEAD (`ledger README.md`, `ledger docs/plans/RETIRED.md`), a false green for a body-only finding (verifier) (fixed in joharness.sh:fr_cites_ledger — a `.md` under `docs/`, outside plans, handover, product and research, whose name holds ledger, finding or divergen)
- r4: a `fixed` verdict leaving the rest "in PR body" is never judged (verifier) (wontfix: built, then measured and removed, see r11; not done, a `not done:` line on this plan's own issue #826)
- r5: `## Decisions` said the pull request closes #826, the plan says `Refs` (verifier) (fixed in this file)
- r6: route lists disagree: leftover.md Rule, § Lead first paragraph and the failure text omit the ledger route or say "on this branch" (verifier) (fixed in .agents/docs/leftover.md, .agents/docs/manager-reference.md, joharness.sh)
- r7: `fr_canonical` is substring-only, so a negated sentence ("the canonical owns nothing here; PR body") is exempt and never judged (verifier) (wontfix: the regex is the base's, unchanged here; not done, a `not done:` line on this plan's own issue #826, which stays open)
- r8: clerk.md §4 still says findings go in the pull request body (verifier) (fixed in .claude/commands/clerk.md)
- r9: the red lines of the fails-without-the-fix run were named, not quoted; passed count differs between two runs (4625 worker, 4623 verifier; both 18 failed) (verifier) (fixed in this file, ## Decisions)
- r10: plan `scope:` still lists glossary.md though no row is built; scope grew past the merge base's plan (verifier) (no change: the maintainer ordered issue #826 folded in and built here, in this session's chat; the plan retires with this pull request)
- r11: the `fixed` trigger reds fixes that only mention the body: 12 of 18 historical `(fixed …` lines naming the body judged unrouted, about 10 of them real fixes; a second count got 12 of 19, 11 unrouted (verifier, both; `git log --all -p -- 'docs/handover/*.md'` through the stage's own logic, 2026-12-04) (fixed in joharness.sh:lint_finding_routes — trigger removed, fixtures r17 and r20 with it)
- r12: ledger route narrowed to `docs/` shuts out a consumer keeping `DIVERGENCES.md` at its root (verifier) (fixed in joharness.sh:fr_cites_ledger — any `.md` blob outside the four `docs/` queue folders whose file name holds ledger, finding or divergen)
- r13: the `not done:` comment on #826 that r4 and r7 cite is unverified (verifier) (no change: the comment is posted when the pull request opens, § Link the issue, on #826)
- r14: `ci` red at dfb0a69d on this file's own r13, whose verdict named the body (verifier) (fixed in this file: r13 reworded to its route)
- r15: removing the `fixed` trigger had no test failing without it (verifier) (fixed in .agents/harness/selftest/review.sh — routesbody r23, a `fixed` line naming the body is not judged)
- r16: a ledger file the branch itself adds routes a finding though nobody reads it yet (verifier) (fixed in joharness.sh:fr_cites_ledger — the file must exist at the merge base)
- r17: manager.md names two routes, § Lead three (verifier) (wontfix: 2 bytes of reading budget left; the paragraph points at § Lead, which holds the ledger route)
- r18: routesbody r22 no longer isolates the `docs/plans/` exclusion of the ledger route: the file is also absent from the base (worker) (wontfix: a ledger-named file under docs/plans on the fixture's base reds two later fixtures; the merge-base test refuses the same input)

## Blockers

None.

## Where to look

- `docs/plans/finding-routes-no-body-only.md` — the item.
