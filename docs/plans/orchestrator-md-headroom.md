---
plan: orchestrator-md-headroom
urgency: normal
agent: sonnet
effort: medium
needs: none
requirement: none
serves: all
issue: 872
scope: .claude/commands/orchestrator.md, .agents/docs/orchestrator-reference.md, .agents/harness/selftest/orchestrated.sh
---

## Goal

`.claude/commands/orchestrator.md` sits 28 bytes under its reading-budget bound (23,600 of 23,628), so every rule change trims unrelated text. Free about 1–2 KB by moving a rarely-firing branch into `orchestrator-reference.md` behind a `ref §` pointer. The bound stays.

## Scope

- `.claude/commands/orchestrator.md` — move one or two blocks that fire rarely and sit OUTSIDE the §2 health table (a table is first-match: no row moves) into the reference behind a one-line `ref § <name>` pointer. Before choosing a block, `grep -n` its distinctive phrases in `.agents/harness/selftest/orchestrated.sh`: pinned text moves only with its pin.
- `.agents/harness/selftest/orchestrated.sh` — re-point any pin (it reads `orchestrator.md` as `$orctext`) at the new home, same assertion; weaken none.
- `.agents/docs/orchestrator-reference.md` — receive the moved text under a `## <name>` heading, wording unchanged.

## Assumptions

- A1: size is 23,600 bytes now — evidence: `wc -c .claude/commands/orchestrator.md` — confidence: high
- A2: the bound derives from the counted figure in `.agents/harness/selftest/reading-budget.sh` (`rb_bound`: counted + 10%) — evidence: that file — confidence: medium; the builder reads the call for `orchestrator.md` first
- A3: the §3 lead-line paragraph is pinned by `orchestrated.sh` (checks "Learned something about an item you do NOT own? Add" and "No backticks inside that span" against `orchestrator.md`) — evidence: `grep -n 'No backticks inside that span' .agents/harness/selftest/orchestrated.sh` — confidence: high

## Out of scope

- Raising any bound.
- Rewording moved text or changing any rule.
- Any change to `orchestrator-reference.md` beyond receiving the moved text (another plan may be filed for #873).

## Acceptance

- `wc -c .claude/commands/orchestrator.md` — at least 1,000 bytes under 23,628.
- `./joharness.sh selftest` — 0 failed (`reading-budget.sh` bounds `orchestrator.md` only; the reference has no bound).
- Every moved rule's `ref §` pointer names a heading that exists: `grep -n '^## <name>' .agents/docs/orchestrator-reference.md`.
- `./joharness.sh ci` and `./joharness.sh verify` — green.

## Where to look

- `.claude/commands/orchestrator.md` — §3 Spawn and §4 Schedule paragraphs, for rarely-firing blocks.
- `.agents/harness/selftest/orchestrated.sh` — pins on `$orctext`.
- `.agents/harness/selftest/reading-budget.sh:rb_bound`.

## Traps

- Never move a §2 health-table row: the table is read first-match every pass, so a move changes the rule.
- Consumers run `./joharness.sh ci` only: selftest is canonical-only, so name no consumer check beyond `ci: pass`.
