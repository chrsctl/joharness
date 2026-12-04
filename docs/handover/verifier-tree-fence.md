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

None yet.

## Blockers

None.

## Where to look

- `joharness.sh:cmd_tree_state` — the new subcommand.
