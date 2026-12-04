---
plan: audit-records-session-cost
urgency: normal
agent: sonnet
effort: high
needs: none
requirement: none
serves: all
issue: none
scope: shared:joharness.sh, .agents/harness/selftest/retro.sh, .claude/commands/retro-audit.md, docs/conduct-log.md
---

## Goal

The harness has money levers (cap, tiers, review rounds) but no record
of what a merged item cost. `orchestrator-reference.md` says
`external_metadata.usage.cost_usd` is frozen or absent on LIVE sessions,
so it decides nothing there. The only measured episode ($619 for four
planning passes) is in a doc because a human wrote it down. Gas City writes
usage per run and reports it by workflow (`gc costs --by-formula`). The
cheapest joharness point to read cost is after the fact: the audit already
samples retired managers and reads their workstream file, which carries
`session:`. After this plan each audit row records that session's
`cost_usd` in a new `cost` column, and `./joharness.sh retro --audit`
prints the total and per-tier sums next to the tally. That gives the owner
a measured cost per merged edge.

## Scope

- `joharness.sh`:
  - the audit sample lines (`cmd_conduct`'s `sample    :` block): each
    sampled branch's line gains ` session <url>` read from the `session:`
    line of its workstream file at the retire's parent (the same blob the
    reviewer reads), or ` session none` when absent or not a
    `https://claude.ai/code/session_…` URL (reuse the URL test
    `retro_candidates` applies).
  - `conduct_rows` — read a header cell `cost` when present; a row with no
    such cell, or `-`, reads `-`; a value matching `^[0-9]+(\.[0-9]+)?$` is
    a cost; anything else reads `?`. Emit it as one more tab field after
    the C-columns (update every consumer of `conduct_rows` output that
    counts fields).
  - `conduct_tally` (the function printing `tally     :`) — one more line:
    `cost      : <sum, 2 decimals> USD over <n> row(s) with a cost; <k>
    without` and, when `n > 0`, per plan tier: `            haiku <usd>
    sonnet <usd> opus <usd> fable <usd> none <usd>`. Tier = the plan's
    `agent:` read the way the sample's risk order already reads it; no
    plan = `none`.
- `.claude/commands/retro-audit.md` — the row format gains a last cell
  `<cost>`: `get_session` on the sample line's session id (the URL's
  `session_…` tail), `external_metadata.usage.cost_usd` as a number with 2
  decimals; `session none`, call refused, or field absent = `-`. Bound:
  7334 bytes (`reading-budget.sh`, 6668 + 10%); today 6996.
- `docs/conduct-log.md` — header gains `cost` as the LAST column (after
  `note`); earlier rows unchanged (the parser reads a missing cell as `-`;
  "Edit no earlier row" holds). One sentence under the C2 paragraph
  saying what `cost` is.
- `.agents/harness/selftest/retro.sh` — cases on a fixture ledger:
  1. header with `cost`, rows `1.50`, `2.25`, `-`, and one old row with
     no cost cell → `cost      : 3.75 USD over 2 row(s) with a cost; 2
     without`. FAILS ON BASE.
  2. sample line carries `session https://claude.ai/code/session_X` when
     the workstream file has it, `session none` when not. FAILS ON BASE.
  3. a `cost` value `abc` reads `?` and is not summed.
  4. the existing C1/C2 tally lines are byte-identical with and without
     the `cost` column.

## Assumptions

- A1: `conduct_rows` locates columns by header name — evidence: `joharness.sh:conduct_rows` — confidence: high
- A2: a retired workstream file holds `session: https://claude.ai/code/session_…` — evidence: `.agents/docs/handover/TEMPLATE.md:session:` — confidence: high
- A3: `cost_usd` is populated on a session that has ended — evidence: none in the repo; `orchestrator-reference.md:Control plane fields` says only that it is frozen or absent on LIVE sessions — confidence: low. The manager runs `get_session` on two retired managers' sessions before building and records the values; both absent = block `product:` with the readings, nothing built
- A4: the audit reviewer can `get_session` a session of the same account — evidence: `.claude/commands/scout.md:usage.cost_usd` — confidence: medium

## Out of scope

- A per-pass or live cost meter. LIVE values are documented as unusable.
- Any budget cap or halt on cost (money: the human's).
- Trace mode (`retro.md`) rows.
- Back-filling cost into earlier rows.

## Acceptance

- `.agents/harness/selftest.sh` — 0 failed; the four cases in it.
- Fails without the fix: commit the build, then
  `git show "$(git merge-base HEAD origin/main)":joharness.sh > joharness.sh && .agents/harness/selftest.sh 2>&1 | grep -c '^  FAIL .*cost\|^  FAIL .*session'; git checkout HEAD -- joharness.sh`
  — 2 or more; quote them.
- `./joharness.sh retro --audit | grep -c '^cost      :'` — prints `1`.
- `wc -c < .claude/commands/retro-audit.md` — at most 7334.
- `./joharness.sh ci` — `ci: pass`; `./joharness.sh verify` — 0 failed.
- SHIPS: `retro --audit` in a consumer prints the `cost      :` line.

## Where to look

- `joharness.sh:cmd_conduct` — sample and tally output.
- `joharness.sh:conduct_rows` — the ledger parser.
- `joharness.sh:retro_candidates` — session URL test.
- `.claude/commands/retro-audit.md:Append one row per sampled stem` — row format.
- `.agents/docs/orchestrator-reference.md:frozen or absent on live sessions` — why after the fact.
- `.agents/harness/selftest/retro.sh` — audit fixtures.

## Traps

- A3 is the plan's risk: measure first; never record a LIVE value.
- Plans `retire-outcome-trailer`, `finish-unmeasured-exit-75`,
  `verifier-tree-fence`, `docs-name-no-plan-stem` and
  `finding-routes-no-body-only` also edit `joharness.sh`: merge
  `origin/main` in, never rebase.
- `docs/conduct-log.md`: header only; edit no earlier row.
- Never raise a reading-budget bound to fit text.
