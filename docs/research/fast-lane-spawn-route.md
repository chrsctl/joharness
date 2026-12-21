---
research: fast-lane-spawn-route
urgency: normal
agent: sonnet
effort: medium
graduates: .agents/docs/orchestrator-reference.md
---

## Question

Does the role routing give a fast-lane task, ordered by a human from an orchestrator session, a role a spawned session can take, or does every such spawn rely on prompt text overriding `/start`?

## Echo

A human in an orchestrator session orders a `plan: fast` fix. Loop step 2 says work the session's role does not own goes to `create_session` "for that role", but no role owns fast-lane work. Whether the spawn is a routed thing or an improvisation decides if a spawned session can be told apart from an orchestrator without the spawner inventing prose each time. Consumer report from `chrsctl/gx`; canonical decides.

## Sweep

`goal-directed`: only the files that route a session to a role, and the files that describe fast lane or human-ordered spawns.

## What would settle it

EITHER WAY: a role, command, or spawn-prompt row on canonical that a spawned session can take for a human-ordered fast-lane fix (then the report is wrong and nothing changes); or no such row, with the only route being prompt text (then the report stands).

## Method

Run in a checkout of canonical at `c5771bd` (`main`):

- `grep -n -i "fast" .agents/harness/AGENTS.md .claude/commands/start.md .claude/commands/manager.md .agents/docs/plans.md`
- `sed -n 14,30p .agents/harness/AGENTS.md` (Loop step 2)
- `sed -n 236,266p .agents/docs/plans.md` (Fast lane)
- `sed -n 10,60p .claude/commands/manager.md` (§0, item kinds)
- `sed -n 6892,6915p joharness.sh` (`cmd_start`) and `sed -n 12095,12125p joharness.sh` (session-start banner)
- `grep -rn -i "ordered directly\|directly by the human\|human orders\|human-ordered\|fast.*spawn\|spawn.*fast" AGENTS.md .agents .claude`
- `sed -n 580,610p .agents/docs/orchestrator-reference.md` and `sed -n 205,222p .agents/docs/orchestrated.md`
- `sed -n 430,447p .agents/docs/orchestrated.md`

## Findings

- **No role owns fast-lane work.** `manager.md` § 0 step 3 lists item kinds as `docs/plans/<plan>.md`, `docs/research/<q>.md`, `docs/product/<r>.md` and `rescope <key>`; `grep -n -i fast .claude/commands/manager.md` prints nothing. `plans.md` § Fast lane says "Dispatch never spawns fast-lane work" (line 260). This sentence is in `plans.md`, not `manager.md`; the consumer's note put it under manager.md, and it should be cited as `plans.md`.
- **Fast lane is an exception to "build needs a plan", not to role routing.** Loop step 2 (`.agents/harness/AGENTS.md` lines 14-24) lists `plan: fast` beside copy and sync tasks as exceptions to "NOTHING builds unplanned", in the same sentence as "work your role command does not own ... = `create_session` for that role". No role is named for the fast-lane case.
- **The default route for an unnamed prompt is the orchestrator.** `cmd_start` (`joharness.sh:6892`) prints "the line below is the default: the ORCHESTRATOR" and routes to `.claude/commands/orchestrator.md`; the session-start banner (`joharness.sh` `cmd_session_start`) says "Neither? You are the ORCHESTRATOR: run /orchestrator". `.claude/commands/start.md` says "Never guess the role" and defers to that output. So a fast-lane spawn whose prompt names neither `/manager` nor `/keeper` is told it is an orchestrator, and must be talked out of it by prompt text.
- **Human-ordered spawns have a template for other roles, not this one.** `orchestrator-reference.md` (line 589 onward) defines "The human orders an extra role session": prompt as the role's row, `--ordered` for clerk and retro, ledger key `<key>=<stamp>+human`. `orchestrated.md` line 208 covers a human-ordered carry of a plan. `grep -rn -i "fast.*spawn\|spawn.*fast\|ordered directly\|directly by the human"` over `AGENTS.md .agents .claude` finds only the "never spawns" sentence above. There is no row for "a `plan: fast` fix, ordered by the human".
- **What does exist for fast-lane work is on the merge side only.** `orchestrated.md` (lines 438-442) and `joharness.sh:ds_fast_retire` recognise a merged fast-lane fix naming `#<n>` in `issue:`, to release a parked defect. So the lane is expected to be used on issues, and dispatch already reads its output, but nothing in the spawn path produces it.
- **Consumer evidence (not re-measured on canonical).** In `chrsctl/gx`, 2026-12-10, an orchestrator session spawned sessions whose prompt said "You are NOT an orchestrator, manager or keeper: this is a `plan: fast` task ... ordered directly by the human". One produced issue #2671 fixed and merged as PR #2675 (branch `claude/fast-2671-reasoning-wording`); a second for #2685 was spawned the same day. Before the human asked for a separate session, the orchestrator began the fix in its own session, against Loop step 2's one-role rule. That is one data point on an override that worked twice, not a failure rate.

So the answer is: every such spawn relies on prompt text overriding `/start`. A routed role does not exist.

## Consequence for the queue

Canonical decides between these; none was tried here.

1. **A human-ordered fast-lane row in `.agents/docs/orchestrator-reference.md`** beside "The human orders an extra role session" (line 589): a prompt template for a `plan: fast` session (no claim line, `plan: fast` workstream file, the `issue:` line, the Fast lane bounds from `plans.md`, "you are not an orchestrator, manager or keeper"). Smallest change; keeps "dispatch never spawns fast-lane work" true, since the human orders the spawn.
2. **A line in Loop step 2** (`.agents/harness/AGENTS.md`) saying `plan: fast` is also an exception to "work your role command does not own goes to `create_session`" when the human orders it, or saying it is not. Needed either way, so the next session does not start the work in the orchestrator's own session.
3. **Optionally**, name the fast-lane session in the `cmd_start` / banner text so "Neither?" has a third reading. This touches `joharness.sh`, which is a core path; it needs a human-merged `human/<stem>` pull request and is the larger change.

Files: `.agents/docs/orchestrator-reference.md`, `.agents/harness/AGENTS.md`, `.agents/docs/plans.md` § Fast lane (one cross-reference); `joharness.sh` only under option 3.

## Verification

Not verified from a separate context: this report was written by one session, which read each quoted passage on canonical's own checkout at `c5771bd`. Claims about line content are GROUNDED in those reads; the claim that no other file carries a fast-lane spawn rule is GROUNDED only in the greps listed under Method, not in a full read of every doc. The consumer evidence is WEAK on canonical's side: it comes from the report's order and was not re-read here.

## Graduates to

`.agents/docs/orchestrator-reference.md`: the human-ordered spawn rows live there, and a fast-lane row belongs beside them.
