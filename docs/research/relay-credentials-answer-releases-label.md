---
research: relay-credentials-answer-releases-label
urgency: normal
agent: opus
effort: medium
graduates: .agents/docs/manager-reference.md
---

## Question

When a `credentials:` answer is typed in the orchestrator's turn rather than on GitHub, does anything guarantee that the blocked manager removes `human-review` from its pull request, and is the Relay order "write `next:`, push, then nudge" enforced or only stated?

## Echo

A consumer (chrsctl/gx) reports one pull request kept `human-review` for hours after the human answered in the orchestrator's turn, while five sibling managers given the same nudge merged. The question is whether canonical's Relay and Release text closes that path, or leaves a gap a manager can fall into. A fix lands in canonical's harness docs, so the answer decides whether to change them.

## Sweep

`goal-directed`: read only the rules the report cites, on canonical's own checkout, plus the one rule they hand off to (`manager-reference.md` § Label at merge).

## What would settle it

- Closed: Relay, Release and Label at merge all accept an answer that exists only in `next:`, AND a selftest or script fails when `next:` is not written and pushed before the nudge.
- Open: any of the three reads an answer from GitHub alone, or nothing checks the order.

## Method

Run in a checkout of canonical `main` (c5771bd):

    grep -n -i "relay" .agents/docs/orchestrator-reference.md
    grep -n -i "human-review" .agents/docs/orchestrated.md
    sed -n 120,170p .agents/docs/manager-reference.md
    grep -rn "relays the human" .agents/harness/selftest/*.sh joharness.sh

The consumer's own measurements (the `gh api` label read, the dispatch row, the comment timestamp) are the reporter's, not re-run here; no GitHub read of PR #2672 was made from canonical's side.

## Findings

- **The cited rules exist on canonical as quoted.** `orchestrator-reference.md` § Relay (line 312): the human's answer typed in the orchestrator's turn counts; Relay = "write it into the workstream file's `next:`, `status: in-progress`, commit 'Orchestrator relays the human's answer', push (GUARD mechanics), drop `notified=`", then NUDGE. `orchestrated.md` § Release: "The agent acting on the answer records `answered: ...` ... THEN removes `human-review`." Line 329: "An agent removes it only from an item carrying its own open question that has an answer." Evidence: the `grep` commands above.
- **Who removes the label is stated once, for the resumed manager, and not for a manager that resumes at merge.** `manager-reference.md` § Question ("Resumed on an answer (Relay writes it into `next:`)") has the manager post `answered:` and remove the label. § Label at merge instead says: "an open question of yours on it ... with an answer = act on it, release, merge; unanswered = block on it again." "Answer" there is the term `orchestrated.md` § Answer defines: the newest counting GitHub comment, else the `approved` label, else "none: still waiting". An answer that exists only in `next:` is neither. Evidence: `sed -n 120,170p` and the § Answer text in `orchestrated.md` (read order 1-3).
- **This is a candidate mechanism for the divergence, not a confirmed one.** The reported PR had already retired its workstream file and sat at merge, so it would take the § Label at merge branch; the reported block was "`product: human-review label on PR`", which is that branch's own `next:` text ("remove it so this merges?"). The five merged siblings are not shown to have been at the same step. Not verified: which branch the manager took, since no transcript was read.
- **The order is stated, not enforced, as far as the files read show.** `grep -rn "relays the human" .agents/harness/selftest/*.sh joharness.sh` returned no hit. `selftest/orchestrated.sh` asserts only the control-session wording ("Orchestrator relays the control session's answer"). The search was limited to those paths; other scripts and checks were not read.
- **`credentials:` is a special case.** § Relay's control-session paragraph (line 324) says a `credentials:` block takes "the human's own typing in YOUR turn or on GitHub". So an in-turn answer is the intended path, and it leaves no GitHub trace for a manager at § Label at merge to find.

## Consequence for the queue

Candidate changes, for canonical to decide:

1. `manager-reference.md` § Label at merge: count an answer carried in `next:` (`Answered on GitHub`, `Decided by the orchestrator`, or the in-turn relay line) as an answer, and release on it. Or say outright that it does not, so the orchestrator knows to post the answer on GitHub.
2. `orchestrator-reference.md` § Relay: for an in-turn answer, name the GitHub trace the orchestrator leaves, if any. Today it leaves none.
3. A selftest line asserting the order (`next:` committed and pushed before the nudge), if canonical wants it enforced; otherwise record that it is advisory.

Files a change would land in: `.agents/docs/manager-reference.md`, `.agents/docs/orchestrator-reference.md`, optionally `.agents/docs/orchestrated.md` § Answer and `.agents/harness/selftest/orchestrated.sh`.

## Verification

Not yet checked from a separate context; the author of these findings is the only reader. Claims 1 and 2 are GROUNDED in files read on canonical `main`. The mechanism in claim 3 is WEAK (inferred from matching text, no transcript). The "not enforced" claim is WEAK (limited grep).

## Graduates to

`.agents/docs/manager-reference.md`: § Label at merge is where a manager decides whether an answer counts.
