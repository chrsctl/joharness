---
plan: orchestrator-md-headroom
urgency: normal
agent: sonnet
effort: medium
needs: none
requirement: none
serves: all
issue: 872
scope: .claude/commands/orchestrator.md, .agents/docs/orchestrator-reference.md
---

## Goal

`.claude/commands/orchestrator.md` sits 28 bytes under its reading-budget bound (23,600 of 23,628), so every rule change trims unrelated text. Free about 1–2 KB by moving a rarely-firing branch into `orchestrator-reference.md` behind a `ref §` pointer. The bound stays.

## Scope

- `.claude/commands/orchestrator.md` — replace one or two rare branches (candidates: §2 health-table rows that only point to a ref section; the §3 lead-line spawn paragraph) with a one-line `ref § <name>` pointer each.
- `.agents/docs/orchestrator-reference.md` — receive the moved text under a `## <name>` heading, wording unchanged.

## Assumptions

- A1: size is 23,600 bytes now — evidence: `wc -c .claude/commands/orchestrator.md` — confidence: high
- A2: the bound derives from the counted figure in `.agents/harness/selftest/reading-budget.sh` (`rb_bound`: counted + 10%) — evidence: that file — confidence: medium; the builder reads the call for `orchestrator.md` first
- A3: the reference file has its own bound — evidence: same selftest — confidence: medium; check headroom before moving

## Out of scope

- Raising any bound.
- Rewording moved text or changing any rule.

## Acceptance

- `wc -c .claude/commands/orchestrator.md` — at least 1,000 bytes under 23,628.
- `./joharness.sh selftest` — 0 failed, both files within bounds.
- Every moved rule's `ref §` pointer names a heading that exists: `grep -n '^## <name>' .agents/docs/orchestrator-reference.md`.
- `./joharness.sh ci` and `./joharness.sh verify` — green.

## Where to look

- `.claude/commands/orchestrator.md` §2 table (line ~139), §3 (line ~184).
- `.agents/harness/selftest/reading-budget.sh:rb_bound`.

## Traps

- `orchestrator-reference.md` is also edited by plan `orchestrator-successor-live` (issue 873, scope overlaps): merge `origin/main` in before editing it, and move whole rows, never reflow the rest.
- Rows the health pass reads every pass must stay in `orchestrator.md`; move only rare ones.
