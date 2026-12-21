---
workstream: relay-credentials-answer-releases-label
status: in-progress
branch: manage/relay-credentials-answer-releases-label
pr: none
plan: relay-credentials-answer-releases-label
issue: none
session: https://claude.ai/code/session_01J1YMK3PA5u1oe14Fttxkzp
agent: opus
updated: 2026-12-21
next: Run ci and the opus verifier on the pushed head, then retire and open the PR
---

## Goal

Settle the research file: does a human answer typed in the orchestrator's turn, carried only in `next:`, release `human-review`, and is Relay's write-push-nudge order enforced or only stated? Graduate the answer into `.agents/docs/manager-reference.md`.

## Decisions

- Answer: OPEN. § Question releases on an answer in `next:`; § Label at merge sent the reader to `orchestrated.md` § A human's answer, which reads GitHub alone. Fixed in § Label at merge.
- Trace = the relay commit, not `next:`: the retire commit deletes the file at exactly this step. Checked on four relays in canonical's history (f81fb7f5, a8fcb1d8, 368a16e8, e7513a85): each one's parent has the question as `next:`, itself the answer.
- Order stays advisory: `guard record` (`joharness.sh:cmd_guard`) covers the push; the nudge is a control-plane message. The manager-side rule (nudge without commit = no answer) covers the wrong order.
- The freeze rule is unchanged: a relayed yes never lifts a freeze.
- `orchestrated.md` and selftest needles are outside a research diff (`research.md`, "What a research file is not"): plan `relayed-answer-release-text`.

## Rejected

- The orchestrator posting the answer on GitHub: its command bars it from GitHub comments; the manager's `answered: relayed:` line leaves the trace.
- A selftest asserting push before nudge: it could only pin the wording, no script sees the nudge.

## Review

## Blockers

None.

## Where to look

- `.agents/docs/manager-reference.md` § Question, § Label at merge
- `.agents/docs/orchestrator-reference.md` § Relay
- `.agents/docs/orchestrated.md`, A human's answer
