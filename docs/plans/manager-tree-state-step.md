---
plan: manager-tree-state-step
urgency: normal
agent: sonnet
effort: high
needs: none
requirement: none
serves: all
issue: 837
scope: shared:.claude/commands/manager.md, .agents/docs/manager-reference.md, .agents/harness/selftest/tree-state.sh
---

## Goal

The tree-state fence (`./joharness.sh tree-state`, PR #836) is described only
in `.agents/docs/subagents.md` ("Moving the tree under a live reviewer"). A
manager reads `manager.md` whole and follows its Loop step 5 / § 4 pointer to
`subagents.md` only for the spawn prompt, so nothing in the file it obeys tells
it to run `tree-state` just before the verifier spawn and just after the
return. After this plan `manager.md` § 4 names that step in a few words and
points at the one full statement, so a manager performs the fence.

## Scope

- `.claude/commands/manager.md` § 4 (Finish) — one short clause: run
  `./joharness.sh tree-state` just before the verifier spawn and just after
  its return; the four-line comparison and the void rule stay in
  `subagents.md`, cited by name.
- `.agents/docs/manager-reference.md` — only if the clause needs a longer
  sentence than `manager.md` can carry: one short subsection, cited from
  `manager.md` by name. Do not restate the void rule a second time anywhere.
- `.agents/harness/selftest/tree-state.sh` — add one case, in the file's own
  `ts_case` style, with a label `manager.md names tree-state`, that
  `manager.md` contains `tree-state`.

## Assumptions

- A1: `manager.md` has no `tree-state` text today — evidence: `git grep -n tree-state -- .claude/commands/manager.md` on the base branch prints nothing — confidence: high
- A2: `manager.md` is at its reading bound: 10277 bytes against bound 10279 (counted 9345 + 10%) — evidence: `.agents/harness/selftest/reading-budget.sh:rb_bound manager.md 9345`, `wc -c < .claude/commands/manager.md` — confidence: high; the manager re-measures
- A3: the fence rule itself is complete in `subagents.md` and needs no change — evidence: `.agents/docs/subagents.md:Fence: the manager runs` — confidence: high

## Out of scope

- Any change to the `tree-state` command or the fence's void rule.
- Raising the `manager.md` reading bound (see Traps).
- `verifier.md`, `orchestrator.md`, other role commands.

## Acceptance

- `git grep -c tree-state -- .claude/commands/manager.md` — prints 1 or more.
- `wc -c < .claude/commands/manager.md` — at most 10279.
- `.agents/harness/selftest.sh` — 0 failed, and the output holds the line labelled `manager.md names tree-state`.
- `./joharness.sh verify` — 0 failed (the diff touches a non-`.md` file under `.agents/harness/`).
- `./joharness.sh ci` — `ci: pass`.
- SHIPS: `.claude/commands/` syncs; in a consumer `git grep -c tree-state .claude/commands/manager.md` after sync prints 1 or more.

## Where to look

- `.claude/commands/manager.md:## 4. Finish` — where the clause goes.
- `.agents/docs/subagents.md:Moving the tree under a live reviewer` — the rule to cite.
- `.agents/harness/selftest/reading-budget.sh` — the bound.
- `.agents/harness/selftest/tree-state.sh` — needles to copy.

## Traps

- `manager.md` has about 2 bytes of room. Make the room by tightening
  existing words in the same file or moving a rare branch to
  `manager-reference.md`; NEVER raise the bound to fit the text.
- Plan `finding-routes-no-body-only` and others may also edit `manager.md`:
  merge `origin/main` in, never rebase.
- `.agents/harness/` names no specific environment.
