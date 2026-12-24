---
plan: question-released-label
urgency: normal
agent: sonnet
effort: high
needs: question-release-needles
requirement: none
serves: all
issue: 1008
scope: .agents/docs/manager-reference.md, shared:.agents/harness/selftest/orchestrated.sh
---

## Goal

A released `question:` issue must not stay in the human's `label:human-review`
inbox for good. Issue 1008, r25 and r26. The maintainer's answer, option 2: "A
manager of that stem removes it and closes the issue when the issue's title is
`question:` and every question on it has an `answered:` line."

## Scope

- `.agents/docs/manager-reference.md` § Question, "Picked up at claim", first
  bullet — a released issue that still carries `human-review`: when its title is
  `question:` and every question on it has an `answered:` line (a footed one, by
  an author with write access), remove `human-review`, then close it
  `completed`. Any question without one: leave the label and the issue. Drop
  "a freeze looks the same, and only a human removes that" for this case only.
  Third bullet, "This is the one case a label comes off with no human answer":
  keep it true.
- `.agents/harness/selftest/orchestrated.sh` — replace the needle holding the
  old sentence with needles for the new rule and both its conditions.

## Assumptions

- A1: the text now keeps the label — evidence: `.agents/docs/manager-reference.md`, `It carries one = leave the label and` — confidence: high
- A2: the needle pins that sentence — evidence: `.agents/harness/selftest/orchestrated.sh`, `It carries one = leave the label and the issue` — confidence: high
- A3: `question-release-needles` adds two needles on the same bullet; its `Either way` clause stays — evidence: `docs/plans/question-release-needles.md` — confidence: high

## Out of scope

- Freezes: an issue without the `question:` title, or a pull request.
- Another actor removing the label: the clerk still skips `question:` issues.

## Acceptance

- `grep -c 'only a human removes that' .agents/docs/manager-reference.md` — `0`.
- New needles FAIL on the old text, and with either condition (title, every
  question answered) deleted from the new text.
- `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — 0 failed.

## Where to look

- `.agents/docs/manager-reference.md`, § Question, "Picked up at claim".
- `.agents/docs/orchestrated.md`, A human's answer — Release, Who acts.
- `.agents/harness/selftest/orchestrated.sh` — the § Question needle loop.

## Traps

- Both conditions hold, or the label stays.
- A test for a fix must FAIL without it.
