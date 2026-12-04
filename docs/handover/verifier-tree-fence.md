---
workstream: verifier-tree-fence
status: in-progress
branch: claude/verifier-tree-fence
pr: none
plan: verifier-tree-fence
issue: none
session: https://claude.ai/code/session_01J1YMK43RxnHcn16mBoBKpX
agent: sonnet
updated: 2026-12-04
next: Build tree-state subcommand, selftest topic, verifier.md and subagents.md rules
---

## Goal

Plan `docs/plans/verifier-tree-fence.md`: `joharness.sh tree-state` fingerprints the checkout so a verifier pass over a moving tree is detectable.

## Decisions

- A1: confirmed — `write-tree` hits in joharness.sh are unrelated (lines ~4194, 4300, merge-tree); nothing fingerprints around a verifier pass.
- A2: confirmed — verifier has Bash per its frontmatter.
- A3: confirmed — selftest case 5 pins it.

## Review

- r1: (verifier) tree-state fences matched: manager before, verifier start, verifier end, manager after all `tree c1f39b8d… head 91d7fce0…` (no change)
- r2: (verifier) index-untouched case carried a dead `x` suffix (fixed)
- r3: (verifier) fence blind to ignored files; subagents.md now says so (fixed)
- r4: (verifier) `trap EXIT` inside leaf cmd_tree_state (wontfix: leaf subcommand, nothing else installs a trap in that process)
- r5: (verifier) manager.md has no tree-state step (wontfix: plan scope names subagents.md as the rule's home; a manager.md step is a follow-up lead)

## Blockers

None.

## Where to look

- `joharness.sh:cmd_tree_state` — the new subcommand.
