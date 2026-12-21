---
plan: relayed-answer-release-text
urgency: normal
agent: sonnet
effort: medium
needs: none
requirement: none
issue: none
scope: shared:.agents/docs/orchestrated.md, shared:.agents/harness/selftest/orchestrated.sh
---

## Goal

`manager-reference.md` § Question and § Label at merge count an answer the
orchestrator relayed (a commit on the manager's branch) and release on it with
`answered: relayed: <who>: <answer>`. `orchestrated.md`, "A human's answer", still
lists GitHub answers alone and two `answered:` forms. Make it agree, and pin
the manager rules so an edit cannot drop them unseen.

## Scope

- `.agents/docs/orchestrated.md`, "A human's answer":
  - **Answer**: one sentence after the read order. For a manager's question,
    none on GitHub is not the end of the read: a relay commit counts too
    (`manager-reference.md` § Question). The clerk's read order is unchanged.
  - **Release**: name the third form, `answered: relayed: <who>: <answer>`, for a
    manager acting on a relayed answer.
- `.agents/harness/selftest/orchestrated.sh`, beside the `manager-reference.md:
  a manager question opens its first line` case, reading the file with
  whitespace folded: needles for
  - § Label at merge: the `git log` command that finds the relay commit;
  - § Label at merge: a relayed "yes" to a freeze releases nothing;
  - § Question: the `answered: relayed:` form and "never a secret's value";
  - § Question: a nudge with no such commit is no answer;
  - § Question: a relay older than the newest `decision needed:` comment
    answers nothing, and with no comment posted the parent's `next:` decides;
  - § Label at merge: the block's `next:` repeats the own question word for
    word;
  - `orchestrated.md`: the third form in Release.

## Assumptions

- A1: no script parses the text after `answered:` — evidence: `grep -n
  'answered:' joharness.sh .agents/harness/*.sh` prints nothing — confidence:
  high

## Out of scope

- `orchestrator-reference.md` § Relay: its order and commit subject stay.
- A check that the push came before the nudge: the nudge is a control-plane
  message no script sees.
- The freeze rule: only a human removes that label.

## Acceptance

- `./joharness.sh ci` — `ci: pass`.
- Each new needle fails with its sentence deleted from the document, one at a
  time; quote the failing lines in the workstream file.
- Consumer side, after its next sync: `grep -c 'answered: relayed'
  .agents/docs/orchestrated.md` prints 1 or more, and its `./joharness.sh ci`
  is green (it skips the canonical selftest or passes it).

## Where to look

- `.agents/docs/orchestrated.md` — "A human's answer", Answer and Release.
- `.agents/docs/manager-reference.md` — § Question, § Label at merge.
- `.agents/harness/selftest/orchestrated.sh` — `mgrreftext`, `mgrrefmd`.

## Traps

- `.agents/harness/selftest/dispatch.sh` matches the restore commands of § Label
  at merge as literal text: do not reword them.
