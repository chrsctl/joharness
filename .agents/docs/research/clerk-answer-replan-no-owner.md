---
research: clerk-answer-replan-no-owner
urgency: normal
agent: opus
effort: high
graduates: .claude/commands/clerk.md
---

<!--
Report from a consumer (chrsctl/gx). Canonical decides. Source: the
transcripts of two gx sessions on 2026-12-04, not a merged edge: the clerk
pass was a no-op (no pull request) and the session it spawned had not merged
when this was filed. Every finding below quotes the command and output.
-->

## Question

When a maintainer answers a clerk's `decision needed:` with an option whose
work rewrites plans the clerk did not write (delete a plan, add one, change
another plan's `needs:` and entry condition), does any role own that work,
or does the clerk have to break its own `## Never` to get it done?

## Echo

gx issue #2401: one plan (`go-worker-agent-memory-lookups`) could never be
dispatched before `go-flip`. The fix deletes it, adds `go-worker-agent-similar`,
moves an arm into `go-agent-knowledge`, and adds a `needs:` entry and a
measured entry-condition line to `go-flip`. The clerk ruled correctly that it
may not do this (`clerk: HUMAN — the fix edits plans a clerk may not, and
moves go-flip's scope`, 2026-12-04T01:23:50Z). The maintainer answered. Then
there was nowhere lawful for the answer to go. If no role owns it, every
answered question of this shape ends in improvisation, as it did here.

## Sweep

`goal-directed`: the clerk, manager § R (surveyor) and harness AGENTS.md
Loop step 2, read on canonical `5047ffe`, against what the two gx sessions did.

## What would settle it

A canonical role or section whose text assigns "apply a maintainer's answer
that edits other plans' bodies, `needs:` or existence" to a named spawn
path, with its trigger. If one exists, the gx clerk misread it. If not, the
gap is real.

## Method

```
grep -n "spawn a session, or run a second pass" .claude/commands/clerk.md
grep -n "create_session" .agents/harness/AGENTS.md
grep -n "the one kind that edits OTHER plans" .claude/commands/manager.md
# gx side, the sessions' transcripts (list_events), and:
gh api repos/chrsctl/gx/issues/2401/comments
gh api repos/chrsctl/gx/issues/2401/events
```

## Findings

- **No role owns a maintainer-ordered rewrite of other plans.** This is the
  gap the others follow from.
  - `clerk.md` forbids the clerk from editing plans it did not write. Its own
    verdict on #2401 said so.
  - `manager.md` § R is "the one kind that edits OTHER plans". It is limited
    to `scope:` lines, and it is triggered only by an `OVERLAP-BOUND`
    `rescope` block (`orchestrated.md` rows 21 and 41;
    `orchestrator-reference.md` 537: prompt `/manager rescope <key>` + the
    block).
  - Nothing else edits another plan's body, `needs:` or existence.
  - On #2401 the clerk's answered verdict said it anyway: `clerk: HOLDS — no
    plan from the clerk; the work is a surveyor's` (comment 7397933630,
    01:31Z). No `rescope` block existed.
  - The clerk then spawned a session titled `surveyor: #2401 ...` with a
    free-form prompt, not `/manager rescope <key>`. That session ran
    `git rm docs/plans/go-worker-agent-memory-lookups.md`, wrote
    `go-worker-agent-similar.md`, and edited `go-flip.md`'s `needs:` and
    entry condition. All of that is outside § R's limit.
  - The spawned session's own workstream file records `agent: opus` for the
    work. It runs at `configured_model: "sonnet"` (`get_session`), the
    surveyor row's tier, because no row fits the work.

- **The clerk's `## Never` contradicts Loop step 2, and the clerk followed
  the Loop.**
  - `clerk.md:262` says never "spawn a session, or run a second pass".
  - `.agents/harness/AGENTS.md:18` says work your role command does not own
    goes to `create_session` for that role, never here.
  - Asked "Can we start" and then "1" by the human, the clerk spawned:
    `create_session` returned `session_01J1YMK7FAzMcCMExJiMn18J`,
    `SESSION_STATUS_PENDING`, at 01:33:30Z.
  - The same shape was filed before, from the orchestrator side: canonical
    #425 (orchestrator improvised a second clerk) and #293 (janitor §5
    ordered a spawn its own Never forbade).

- **"One pass" is stated, not measured: the prelude said GO twice in one
  clerk session.**
  - `timeout 600 ./joharness.sh role clerk` printed `GO clerk-2026-12-04-c`.
    After the human applied `approved` (issue events:
    `2026-12-04T01:31:25Z labeled approved`), the same session ran it again
    and got `GO clerk-2026-12-04-d`.
  - The clerk called it "the answered-question follow-up and not a full
    second pass". The guard did not decide that. The session did.

- **A label answer cannot carry an amended option, so the issue's record and
  the work diverge.**
  - The maintainer's decision was "option 1, amended": delete
    `go-worker-agent-memory-lookups`, move `_product` into
    `go-agent-knowledge`. A Claude session relayed it at their request, so it
    carried the footer and counted for nothing. That is correct under
    `orchestrated.md`, A human's answer.
  - The human then applied `approved`. That selects the `(recommended)`
    option as written.
  - The posted verdict records `answered: option 1`: "trims
    `go-worker-agent-memory-lookups` to `_product`".
  - The spawn prompt and the spawned session follow the amendment: the
    session ran `git rm` on that plan.
  - The issue now records one decision while the branch carries another.
    This is not a footer-rule defect. It is the cost of the gap in the first
    finding: an answer whose work no role owns gets routed by hand.

Dropped: 1. The spawned session ran `./joharness.sh who` and got `ERROR:
unknown subcommand 'who'`. `/who` is a slash command (`.claude/commands/who.md`),
and `help` never offered it as a subcommand. That was the session's misreading,
not a guard stating a wrong fact.

## Consequence for the queue

Canonical decides. Candidate shapes, none asserted:

- An owner for an answered question whose work edits other plans. It could be
  a manager kind beside `rescope` (say `/manager replan <issue>`, opus
  tier), spawned by the orchestrator when it reads an answered clerk HOLDS.
  The clerk would then neither edit nor spawn.
- Or widen § R, with its tier and trigger stated.
- `clerk.md` § Never and Loop step 2 say which wins for the clerk. Today a
  clerk that obeys one breaks the other.
- `role clerk` refuses a second GO in a session that already got one, or the
  answered-question follow-up is named as lawful.

## Verification

Not yet verified from a context that did not produce it. The canonical
verifier should re-read gx #2401's comments and events, and the two
transcripts: clerk `session_01J1YMK4tiNVHBqXAfeYUnbs`, spawned
`session_01J1YMK7FAzMcCMExJiMn18J`.

## Graduates to

`.claude/commands/clerk.md`. That is where the clerk meets the answer it
cannot apply. The fix may instead land in `manager.md` § R or
`orchestrator-reference.md`'s spawn table, if canonical picks the
new-kind shape.
