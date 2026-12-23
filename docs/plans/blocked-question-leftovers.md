---
plan: blocked-question-leftovers
urgency: normal
agent: sonnet
effort: high
needs: none
requirement: none
issue: 992
scope: .agents/docs/manager-reference.md, .claude/commands/manager.md, shared:.agents/harness/selftest/dispatch-park.sh, shared:.agents/harness/selftest/orchestrated.sh
---

## Goal

Close the points `blocked-question-has-an-item` left open (issue 992), all but
r54: a selftest case that proves nothing, and four places where the question
protocol loses an answer or names a relay that is not there.

## Scope

- `.agents/harness/selftest/dispatch-park.sh` — r52: add a STARVED claim past
  its bound with NO `drafted:` (`dfstarve` with `''` as fifth argument; leaving
  it out is an unbound variable and kills the topic) and assert
  its row carries `STARVED UNASKED` and not `UNASKED: no GitHub item`.
- `.agents/docs/manager-reference.md` § Question:
  - r53: a released claim's `question: <stem>` issue is picked up by the next
    manager of that stem, at claim time, not only when it asks again: an
    answer there is acted on and released. Question gone because the queue
    absorbed the block (the claim was released on a `needs:` edge) = the
    existing closing rules do not fire (the issue still carries
    `human-review`), so write this one: ONE comment with the evidence and the
    footer, then remove `human-review`, then close `completed`. Only on an
    issue titled `question:` that carries that stem's question; never on a pull
    request, a freeze, an issue without the `question:` title, or one another
    live branch claims. Say in § Question that this is the
    one case a label comes off with no human answer.
  - r68: the "nudge" bullet says to act on `next:`, relay or not.
  - r69: the typed-answer bullet drops the claim that nothing resumes the
    manager, and the recheck paragraph reads `## Decisions` for a typed answer
    to the standing question first. The freeze still holds the merge.
- `.claude/commands/manager.md` § 1 — a pointer to that rule at the claim
  step. The file is 43 bytes under its `reading-budget` bound: trim words in
  the same section to make room, never raise the bound.
- `.agents/docs/manager-reference.md` § Label at merge — r66: also look for an
  answer the human typed (`Answered here by the human:` in the workstream
  file's history), not only commit subjects `Orchestrator relays the `.
- `.agents/harness/selftest/orchestrated.sh` — update the needles that pin the
  r68 and r69 wording, and add one needle each for r53, r66, r68 and r69 on the
  new wording.

## Assumptions

- A1: the `own-q` case passes with the `[ -n "$sunasked" ] ||` guard deleted — evidence: clerk mutation run of the topic alone, 2026-12-23: `493 passed, 0 failed` — confidence: high
- A2: every closing case of a `question:` issue is the asking manager's act, and `release` writes only `status: abandoned` — evidence: `.agents/docs/manager-reference.md` § Question; `.agents/docs/orchestrator-reference.md` § Release — confidence: medium (reasoned from text, not reproduced)
- A3: the typed-answer path writes no `Orchestrator relays the ` commit — evidence: `.agents/docs/manager-reference.md` § Label at merge — confidence: medium
- A4: `QUESTION RECHECK` can wake a manager whose answer was typed under a freeze — evidence: `joharness.sh:question_recheck` passes a `product:` or `interface:` block with `rests:` that is past its hours and under two rechecks; of `product:` texts it refuses only the `human-review label on PR` form — confidence: medium

## Out of scope

- Letting the orchestrator post or close anything on GitHub.
- `joharness.sh`: no dispatch change.

## Issue remainder

- r54: may the orchestrator post the question for the `stalled:` and `respawns:` blocks it writes, so they reach the `human-review` inbox? Asked on issue 992.

## Acceptance

- The new r52 case FAILS with the `[ -n "$sunasked" ] ||` guard deleted; say so in `## Review`.
- `JOHARNESS_SELFTEST=always ./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — `0 failed`.
- Each of the four new needles (r53, r66, r68, r69) FAILS against the base's text of the file it reads; say so in `## Review`.
- SHIPS: in a synced consumer, `grep -c 'Answered here by the human' .agents/docs/manager-reference.md` prints 2 or more (1 today).

## Where to look

- `.agents/docs/manager-reference.md:## Question` — r53, r68, r69.
- `.agents/docs/manager-reference.md:## Label at merge` — r66.
- `.claude/commands/manager.md:Claim` — the step r53 hooks into.
- `.agents/harness/selftest/reading-budget.sh:rb_bound` — the byte bound.
- `.agents/harness/selftest/dispatch-park.sh:dfstarve` — the fixture.
- `.agents/harness/selftest/orchestrated.sh:nothing resumes you` — the needle.

## Traps

- `dispatch-park-stale81-fixture` also edits `dispatch-park.sh`.
- Never drop a needle to get green; rewrite it to the new wording.
