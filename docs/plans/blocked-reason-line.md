---
plan: blocked-reason-line
urgency: normal
agent: sonnet
effort: medium
needs: none
requirement: none
serves: all
issue: none
scope: joharness.sh, .agents/harness/selftest/dispatch.sh, .agents/docs/orchestrated.md
---

## Goal

Six managers blocked on one rejected registry token showed in `dispatch` as a
bare count (`8 manager(s) blocked`), so nothing told the orchestrator that one
answer would release six. The research `shared-cause-blocks-one-release`
settled that § Relay (`.agents/docs/orchestrator-reference.md`, "One cause,
several blocks") lets one typed answer release every matching row. This plan
makes the candidates visible: under the count, one line per reason word that
two or more counted blocks share.

## Scope

- `joharness.sh` — `cmd_dispatch`: where a row gets the flag `BLOCKED: the
  human's, holds no slot`, and only when `block_reason_ok` accepts its
  `next:`, append `<reason>` TAB `<plan stem>` to a new accumulator, as
  `mergewait` does. `<reason>` is the text before the first `:`, a leading
  quote stripped. A row whose block waits on a pull request (already on the
  `wait on a human merge` line) is not appended. Directly after the existing
  `manager(s) blocked: report to the human, never respawn` line, print for
  each reason with two or more rows, in first-seen order:
  `            <n> of them on <reason>: <stem>, <stem> — one cause? read their next: together (ref § Relay)`
  The existing count line stays byte for byte.
- `.agents/harness/selftest/dispatch.sh` — cases: (i) two blocks opening
  `credentials:` and one `product:` = one line naming the two stems, none for
  `product`; (ii) two blocks with different reasons = no such line; (iii) a
  block whose `next:` opens with no reason word joins no line.
- `.agents/docs/orchestrated.md` — one row in the command table beside the
  `dispatch` wait line row, saying what the line means and that it orders
  nothing.

## Assumptions

- A1: the count line and the per-row flag are the only places dispatch
  reports a human's block — evidence: `grep -n "manager(s) blocked\|BLOCKED:
  the human's" joharness.sh` — confidence: high
- A2: `mergewait` shows the accumulator plus `awk` grouping pattern to copy —
  evidence: `joharness.sh:mergewait` — confidence: high

## Out of scope

- Reading a host, service or key out of `next:`: it is free text a branch
  writes, and `crm-all.sh` or `manager.md` is as host-shaped as
  `npm.pkg.github.com`. The reason word is a closed list.
- Any release, relay or verdict-word change: the line reports only.
- `defect:`, `RELEASE:` and STARVED rows: they have lines of their own.

## Acceptance

- `./joharness.sh selftest 2>&1 | grep -c 'FAIL'` — `0`, the three new cases
  listed as passing.
- Case (i) reds with the `joharness.sh` change reverted.
- `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — `0 failed`.

## Where to look

- `joharness.sh:mergewait` — the pattern: gather per row, group in `awk`.
- `joharness.sh:block_reason_ok` — the closed reason list.
- `.agents/harness/selftest/dispatch.sh:never respawn` — the count's test and
  the fixture that parks a manager.

## Traps

- Text in `next:` is branch-written data: print the reason only after
  `block_reason_ok` accepted it, never the rest of the line.
- Never skip, disable or quarantine a test to get green.
