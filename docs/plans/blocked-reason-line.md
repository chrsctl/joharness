---
plan: blocked-reason-line
urgency: normal
agent: sonnet
effort: medium
needs: none
requirement: none
serves: all
issue: none
scope: joharness.sh, .agents/harness/selftest/dispatch.sh, .agents/docs/orchestrated.md, .agents/docs/orchestrator-reference.md
---

## Goal

Six managers blocked on one rejected registry token showed in `dispatch` as a
bare count (`8 manager(s) blocked`), so nothing told the orchestrator that one
answer would release six. The research `shared-cause-blocks-one-release`
settled that § Relay (`.agents/docs/orchestrator-reference.md`, "One cause,
several blocks") lets one typed answer release every matching row. This plan
makes the candidates visible: under the count, one line per outside-cause
reason word (`credentials:`, `github:`, `hardware:`) that two or more counted
blocks share.

## Scope

- `joharness.sh` — `cmd_dispatch`: where a row gets the flag `BLOCKED: the
  human's, holds no slot`, and only when its `next:` opens with
  `credentials:`, `github:` or `hardware:` (the words § Relay lets one answer
  cover), append `<reason>` TAB `<plan stem>` to a new accumulator, as
  `mergewait` does. `<reason>` is the text before the first `:`, a leading
  quote stripped. Directly after the existing
  `manager(s) blocked: report to the human, never respawn` line, print for
  each reason with two or more rows, in first-seen order:
  `            <n> of them on <reason>: <stem>, <stem> — one cause? read their next: together (ref § Relay)`
  The existing count line stays byte for byte.
- `.agents/harness/selftest/dispatch.sh` — cases: (i) two blocks opening
  `credentials:` and two `product:` = one line naming the two `credentials`
  stems, none for `product`; (ii) one `credentials:` and one `github:` block = no such line; (iii) a
  block whose `next:` opens with no reason word joins no line.
- `.agents/docs/orchestrated.md` — one row in the command table beside the
  `dispatch` wait line row, saying what the line means and that it orders
  nothing.
- `.agents/docs/orchestrator-reference.md` — § Relay, "One cause, several
  blocks": one clause naming the line as where the candidates show.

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
- Every other reason word, STARVED (`conflict:`) and `core path:` included: a
  choice, or a wait with a line of its own.

## Acceptance

- `bash .agents/harness/selftest.sh` — last count line reads `0 failed`; the
  three new cases listed as passing.
- Case (i) reds with the `joharness.sh` change reverted.
- SHIPS, consumer side: in a consumer checkout after its sync,
  `./joharness.sh dispatch` exits 0, and prints the line when two blocked
  claims there share one of the three words.
- `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — `0 failed`.

## Where to look

- `joharness.sh:mergewait` — the pattern: gather per row, group in `awk`.
- `joharness.sh:block_reason_ok` — how a reason word is matched, the leading
  quote included.
- `.agents/harness/selftest/dispatch.sh:never respawn` — the count's test and
  the fixture that parks a manager.

## Traps

- Text in `next:` is branch-written data: print only the matched
  word, never the rest of the line.
- Never skip, disable or quarantine a test to get green.
