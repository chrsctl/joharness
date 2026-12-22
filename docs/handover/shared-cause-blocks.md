---
workstream: shared-cause-blocks
status: in-progress
branch: claude/research-shared-cause-blocks
pr: none
plan: shared-cause-blocks-one-release
issue: none
session: https://claude.ai/code/session_01J1YMK5jehW7FzTgG3HJra4
agent: opus
updated: 2026-12-21
next: Verifier re-pass over the fix commit, then retire (delete node + this file), PR, finish, merge
---

## Goal

Settle `docs/research/shared-cause-blocks-one-release.md`: does dispatch or the
relay treat N blocks with one external cause as one block?

## Decisions

- Answer: no as reported, with one correction. Dispatch does group by cause
  where git can settle it (`PARKED #<n>`, the `wait on a human merge` line);
  the node's "no awk keyed on next: precedes it" missed that. An outside cause
  has no such trace, and `credentials:` is outside `RELEASE:`.
- One typed answer covers sibling rows: graduated into § Relay. Facts only,
  never a choice; human-typed gate unchanged.
- Dispatch line keyed on the reason word, not a host: plan
  `blocked-reason-line`.

- Research step on the sibling match (r17, r20, r24 swung one sentence).
  It must: (1) match a host-only row when the human names its key; (2) let
  "GitHub is back" cover outage rows that name no host; (3) never cover a
  refusal by rule; (4) read the same to two sessions. (1)+(2) want a loose
  place test, (3) a strict one. Resolved with two tests, one rule per case:
  place (loose) AND kind of failure (strict); unclear = report, no relay.

- `hardware:` is out of the rule and the plan: a choice. Its rows
  often name only a missing tool, which the place test cannot match (some do
  name a service: 047dbf06, Docker Hub 429).

## Rejected

- Manager cites a sibling's open question instead of posting its own: it reads
  no other branch, and its own item would carry nothing to answer or release.
- Orchestrator curls the cause before relaying: the manager re-runs the failed
  command anyway; a wrong relay costs a wake, a slot
  and a new question.
- A GitHub answer covering siblings: each label needs its own answer to come
  off (orchestrated.md, Release).

## Review

- r1: (verifier) blocked-reason-line acceptance names no real subcommand and greps FAIL, which passing names hold (fixed: selftest.sh count line)
- r2: (verifier) the planned line would call two product: blocks one cause, against § Relay (fixed: credentials:, github:, hardware: only)
- r3: (verifier) plan scope and out-of-scope disagree on STARVED rows (fixed: conflict: never joins the line)
- r4: (verifier) dispatch cuts next: at ` #`, hiding the host the match needs (fixed: § Relay reads the workstream file; the cut itself is open as #899)
- r5: (verifier) sibling relay reads as "another question's answer" (fixed: stated as the answer to each matching row's own question)
- r6: (verifier) the filed plan would make § Relay's dispatch sentence false, file not in scope: (fixed: sentence dropped, file added to scope:)
- r7: (verifier) "costs one wake" understates a wrong match (fixed: wake, slot, new question and label)
- r8: (verifier) gx reading stated as fact, dated story (fixed: marked WEAK, date dropped)
- r9: (verifier) node keeps a refuted claim and no grades (fixed: ## Verification written before the delete)
- r10: (verifier) SHIPS plan names no consumer-side check (fixed: acceptance line)
- r11: (verifier) stalled:, respawns:, defect: in neither class (fixed: any other reason word answers its own question only)
- r12: (verifier) next: stale (fixed: rewritten)
- r13: (verifier) selftest reds "first name not listed" now and then, SIGPIPE under pipefail, on origin/main too (wontfix: outside the item, filed #903)

- r14: (verifier) re-pass prompt carried a note beyond the listed fields (no change: process only, judged as if absent)
- r15: (verifier) ci red, plan declares orchestrated.md bare while two plans share it (fixed: shared:)
- r16: (verifier) r6's fix claims orchestrator-reference.md against successor-cover-wake (fixed: dropped from the plan, no edit there is needed)
- r17: (verifier) "GitHub is back" does not say whether github: names the service (fixed: it does)
- r18: (verifier) plan Goal states the gx reading as fact (fixed: marked WEAK)
- r19: (verifier) pass over f5ed9f14..1a917df9: 4 findings (no change)
- r20: (verifier) r17's fix makes every github: row match, a refusal included (fixed: the row's words must name the failure, the reason word alone never matches)
- r21: (verifier) r6 rewritten after the fact (fixed: restored, r16 carries the correction)
- r22: (verifier) lines not re-flowed (fixed)
- r23: (verifier) pass over 6cb08b62..c8d7b2fd: 4 findings (no change)
- r24: (verifier) r20's fix drops the host match: "token renewed" covers no row naming only host and 401 (fixed: two tests, place and kind of failure)
- r25: (verifier) third swing on one sentence with no research step (fixed: step in ## Decisions, trailer on this commit)
- r26: (verifier) ## Rejected still says one wake (fixed)
- r27: (verifier) plan case line not re-flowed (fixed)
- r28: (verifier) pass over 05901be2..7068cb0a: 4 findings (no change)
- r29: (verifier) hardware: rows admitted, their failure kind has no clause (fixed: tool or capacity added, limit lifted)
- r30: (verifier) a row naming only the key is undecided (fixed: key and host are one place, either side)
- r31: (verifier) research step records no raised tier or effort (no change: opus session, tier not switchable in place; the step listed all four requirements first)
- r32: (verifier) one Rejected line not re-flowed (fixed)
- r33: (verifier) pass over 7068cb0a..fad3c26a: 4 findings (no change)
- r34: (verifier) a hardware: row naming only the tool passes no place test (fixed: hardware: dropped, Decisions)
- r35: (verifier) two keys on one host match each other (fixed: two different keys never do)
- r36: (verifier) "a limit supplied" misworded (fixed: gone with hardware:)
- r37: (verifier) r32 still wraps early (no change: this file is deleted at retire)
- r38: (verifier) pass over 2f0bb85e..751ae237: 5 findings (no change)
- r39: (verifier) a host-only row matches when a different key of that host was renewed (wontfix: the row does not say which key, the resumed manager re-runs and blocks again; the host-only row is the case the rule exists for)
- r40: (verifier) a github: rate limit has no kind clause (fixed: limit lifted, a 429)
- r41: (verifier) plan's out-of-scope reason does not fit hardware:, no case pins it (fixed: reason and case iv)
- r42: (verifier) why hardware: is out lives only in this file (fixed: in § Relay's Why)
- r43: (verifier) plan lines not re-flowed (fixed)
- r44: (verifier) pass over 95f8ff18..e26a991b: 4 findings (no change)
- r45: (verifier) "no place can match" for hardware: is false, 047dbf06 names Docker Hub 429 (fixed: stated as a choice, "often")
- r46: (verifier) hardware: sentence splits the WEAK tag from its claim (fixed: moved after it)
- r47: (verifier) opening list lacks "a limit lifted" (fixed)
- r48: (verifier) plan's out-of-scope reason still misfits stalled:, respawns: (fixed: one reason for all)
- r49: (verifier) pass over e26a991b..c4eb9f16: 2 findings (no change)
- r50: (verifier) "often name only a missing tool" has no evidence, both recorded rows name Docker Hub (fixed: claim deleted, the exclusion stays a choice)
- r51: (verifier) plan says "these two" without naming them (fixed: named)

## Blockers

None.

## Where to look

- `joharness.sh` dispatch verdict ("manager(s) blocked") and needs-edge scan
- `.agents/docs/orchestrator-reference.md` § Relay
