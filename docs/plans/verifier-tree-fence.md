---
plan: verifier-tree-fence
urgency: normal
agent: sonnet
effort: high
needs: none
requirement: none
serves: all
issue: none
scope: shared:joharness.sh, .agents/harness/selftest/tree-state.sh, shared:.agents/harness/selftest.sh, .claude/agents/verifier.md, shared:.agents/docs/subagents.md
---

## Goal

The verifier "fixes nothing", and "while it lives the tree holds still"
(`subagents.md`). Both are text only: a verifier with Bash can write, and
a manager can edit mid-pass, and nothing would show either. A pass taken
over a moving tree measured something other than the diff it reports on.
Gas City's review quorum makes each reviewer compare `git status` before
and after its pass to prove it changed nothing. After this plan
`./joharness.sh tree-state` prints one fingerprint of the checkout (HEAD
plus tracked changes plus untracked files). The verifier prints it first
and last, and the manager compares it with its own reading taken before
the spawn and after the return. Any mismatch voids the pass.

## Scope

- `joharness.sh` — new subcommand `tree-state` (`cmd_tree_state`, routed
  in `main`, one help line in the header comment): prints exactly one line
  `tree <40-hex> head <40-hex>`. `<tree>` = `git write-tree` of a
  temporary index (`GIT_INDEX_FILE` = a `mktemp` file, removed on exit)
  built by `git read-tree HEAD` then `git add -A` (untracked non-ignored
  files included, ignored excluded). Never touches the real index or the
  working tree. Outside a git work tree = `die`.
- `.agents/harness/selftest/tree-state.sh` — new topic, listed in
  `SELFTEST_TOPICS`:
  1. same tree twice → identical lines.
  2. edit a tracked file → `tree` differs, `head` same.
  3. add an untracked file → `tree` differs.
  4. add an ignored file → `tree` unchanged.
  5. real index unchanged: `git diff --cached --quiet` before and after
     with a staged change present → staged set identical.
  6. commit → `head` differs.
  All FAIL ON BASE (no subcommand).
- `.claude/agents/verifier.md` — one rule: first and last act, run
  `./joharness.sh tree-state` and put both lines, labelled `tree-state
  start:` and `tree-state end:`, at the top of the report. Bound: 6832
  bytes (`reading-budget.sh`, 6211 + 10%); today 6496.
- `.agents/docs/subagents.md`, bullet **Moving the tree under a live
  reviewer** — add: the manager runs `tree-state` just before the spawn
  and just after the return; all four lines (manager before, verifier
  start, verifier end, manager after) equal = the pass stands; any differ
  = the pass is void: record `- rN: (verifier) tree moved during the pass
  (no change: re-run)` in `## Review` and spawn one fresh pass on a
  detached worktree at the committed head (the existing alternative in
  that bullet). A verifier report with no `tree-state` lines = void the
  same way.

## Assumptions

- A1: nothing in the harness fingerprints the tree around a verifier pass today — evidence: `git grep -n "tree-state\|write-tree" -- joharness.sh .agents .claude` on the base prints nothing — confidence: high
- A2: the verifier has Bash and the repo checkout — evidence: `.claude/agents/verifier.md` frontmatter `tools:` — confidence: high
- A3: `git add -A` under a temporary `GIT_INDEX_FILE` leaves the real index alone — evidence: git documentation of `GIT_INDEX_FILE`; case 5 pins it — confidence: high

## Out of scope

- A `ci` gate on `## Review` for the tree lines: the record is the
  manager's; `ci` cannot see a subagent's report.
- Changing the verifier's tools or making it read-only by permission
  (`.claude/settings.json` is a core path).
- Worker subagents: they write by design.

## Acceptance

- `.agents/harness/selftest.sh` — 0 failed; topic `tree-state` in it.
- Fails without the fix: commit the build, then
  `git show "$(git merge-base HEAD origin/main)":joharness.sh > joharness.sh && .agents/harness/selftest.sh 2>&1 | grep -c '^  FAIL .*tree'; git checkout HEAD -- joharness.sh`
  — 6 or more; quote them.
- `./joharness.sh tree-state` — one line matching `^tree [0-9a-f]{40} head [0-9a-f]{40}$`; `git status --short` identical before and after.
- `wc -c < .claude/agents/verifier.md` — at most 6832.
- This branch's own verifier pass carries both `tree-state` lines; the
  workstream file's `## Review` says they matched.
- `./joharness.sh ci` — `ci: pass`; `./joharness.sh verify` — 0 failed.
- SHIPS: `./joharness.sh tree-state` in a consumer after sync prints the line.

## Where to look

- `joharness.sh:main()` — subcommand routing.
- `joharness.sh:usage()` — help is the header comment.
- `.agents/docs/subagents.md:Moving the tree under a live reviewer` — the rule.
- `.claude/agents/verifier.md` — report shape.
- `.agents/harness/selftest.sh:SELFTEST_TOPICS=(` — topic list.

## Traps

- `tree-state` must never write the real index: a verifier running it
  would then change the tree it fingerprints.
- Plans `retire-outcome-trailer`, `finish-unmeasured-exit-75`,
  `audit-records-session-cost`, `docs-name-no-plan-stem` and
  `finding-routes-no-body-only` also edit `joharness.sh`: merge
  `origin/main` in, never rebase.
- Never raise a reading-budget bound to fit text.
