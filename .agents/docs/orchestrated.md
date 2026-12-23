# How the harness runs

One mode. No human is present: ONE controller sits above the queue — a
low-tier orchestrator session reads it, spawns a manager per item under a cap,
watches them, and kills a stuck one after its handover is written. The role
files carry the operative rules: [`orchestrator.md`](../../.claude/commands/orchestrator.md)
and [`manager.md`](../../.claude/commands/manager.md). This page says what the
pieces are and why the bounds sit where they do.

Role, health and dispatch ideas adapted from
[Gas Town](https://github.com/gastownhall/gastown) (Steve Yegge, MIT), read at
commit `649b832` — docs only, no text reproduced (`.agents/NOTICE`).

| Where | What it does |
| --- | --- |
| `joharness.sh:unattended` | The ONE predicate the boundary, the marking and `authority` read. |
| `session-start` banner | Routes by role: prompt names `/manager <item>` = manager; nothing named = orchestrator, run `/orchestrator`. Prints the core-path boundary. |
| Queue hook | Marks a plan with ANY core path (`./joharness.sh protocol-paths`) in `scope:` `CORE ONLY` and ranks it after every other free plan. Prints `in flight: <free> overlaps <claimed> on <path>` per collision with a held plan. |
| `./joharness.sh dispatch` | The orchestrator's one read: the human's numbers, managers in flight with push age and marks (`STALL?`, `LOOP?`, `CEILING?`), slots under the cap, the spawn order with waves and `HOLD`s, the `deferred  :` lines for held requirements, the cycle lines, one verdict. Reports only. |
| `dispatch` wait line | Under any verdict, when claims are parked `core path: waiting on #<N>` and the base carries no merge of #<N>: `<n> pull request(s) wait on a human merge: #<N> (<stem>), …`. Read from git, so a closed pull request stays listed until the human answers the block. The verdict word is unchanged; the orchestrator reports the line and pushes each pull request to the human once per run. |
| `dispatch` shared-reason line | Under the blocked count, when two or more counted blocks open with the same `credentials:` or `github:` word: `<n> of them on <reason>: <stem>, … — one cause? read their next: together (ref § Relay)`. One line per word. A hint only: it orders nothing, releases nothing and changes no verdict. |
| `dispatch` verdict `OVERLAP-BOUND` | Slots free but every free plan HELD behind work in flight. A `rescope :` block names the holder key and the held paths; the verdict spawns ONE surveyor to correct the `scope:` declarations. |
| `./joharness.sh release` (no argument) + `release   :` lines | The report of claims to release, in the dispatch read too. `stale, session gone?` (stale claim, in-progress/review/no status, no `pr:`; the caller proves the session ARCHIVED or not found first), `done, no pull request` (`status: done, pr: none`, a `plan:` named, whole branch diff workstream files, stale), `queue holds it by needs: <stem>` or, that item retired since, `queue held it by needs: <stem>` (no session check). Report-only `no claim: plans not landed: <stems>`: a doc-only branch that never claimed; nothing is written, a human re-files the plans. A stale claim that does not qualify is listed indented with why. Writes nothing. |
| `./joharness.sh release <branch>...` | The write: releases each listed branch through the guard and the lease (`status: abandoned`), refuses any other with the reason. Subjects `release: session gone (<date>)`, `release: done, no pull request (<date>)`, `release: the queue holds <plan> by a needs: edge (<date>)`, `release: <plan> waited on <stem>, which has retired (<date>)`. Deletes nothing; git only, never the GitHub API. Output per file: `release   : <branch>  <path>  <reason>` or `... plan <p>  held by needs: <s>` (`, now retired` after it for a retired item), then `pushed    : <branch> <sha>`. |
| `./joharness.sh release --human <branch>...` (alias `halt`) | A human's order, never a session's judgement: any age, any status, `pr:` allowed; on an edge branch it restores the branch's own retired record, released. Subject `release: a human released the claim (<date>)`. The item returns to the queue; the session and any pull request stay the control plane's and the human's. |
| `RELEASE:` row flag + `release DUE` | A block the queue has since absorbed (#626). Dispatch prints a parked claim `RELEASE: the queue holds it by needs: <stem> since <date>, holds no slot` when its `next:` opens with a reason word the queue can answer (a manager.md §3 reason, not `money:`, `credentials:`, `hardware:`, `core path:`, `github:`, `respawns:`, `defect:`), names `<stem>` as a token, and carries no `pr:`, and its plan on the base is `blocked by:` that `needs: <stem>` edge, added after the park. The item `<stem>` gone from the base reads `the queue held it by needs: <stem> since <date>, now retired`: the wait is over, and no label is left to say so. The tail line `release DUE: <branches>` names every stale, done and needs: branch (a needs: one at once; a stale or done one only once its session reads ARCHIVED or not found); the orchestrator runs `release <branch>...` on it. The session stays alive and may set the word back. Every other block stays the human's. |
| `./joharness.sh clerk` + `clerk :` line | Open issues become plans only through the clerk (`dispatch` reads `docs/plans/` only). Clock-driven, dated from git, a new open issue (`JOHARNESS_ISSUE_CLERK_HOURS`, dispatch's `clerk issue read:` line, read by the orchestrator) also calls it early, at most one in flight, a `yielded` one aside (`joharness.sh:cmd_clerk`, `.claude/commands/clerk.md`). Orthogonal to the verdict. |
| `./joharness.sh analysis` | One unmerged branch's condition (BLOCKED / STALL? / LOOP?) beside the base branch's current conf. Read by hand; spawns nothing. |
| `./joharness.sh scout` + `scout :` line | No clock, no backlog trigger, no DRAINED gate: a pass runs on the reviewer's order or on a `scout` issue waiting on the scout (`orchestrator-reference.md`, "A scout issue needs the scout"). Every misread fails closed — never a second scout (`joharness.sh:cmd_scout`, `.claude/commands/scout.md`). |
| `./joharness.sh retro --audit` + `retro : audit` line | A sample of retired managers' own artifacts, read for how the item was worked, never the diff. Clock-driven, dated from `docs/conduct-log.md`, due early past `JOHARNESS_RETRO_FLOOR_HOURS` on a full sample; every misread fails closed (`.claude/commands/retro-audit.md`). |
| `./joharness.sh retro` + `retro : trace` line | Sessions that did not come back clean (blocked, abandoned, killed), plus the oldest untraced audit CONCERN, read from their transcripts for the check that should have caught each failure. Clock-driven, dated from `docs/retro-log.md`, due early on a claim the queue can hold (no floor) and, past `JOHARNESS_RETRO_FLOOR_HOURS`, on a claim parked `stalled:` or `respawns:`, an untraced audit CONCERN, or a full sample; every misread fails closed (`joharness.sh:cmd_retro`, `.claude/commands/retro.md`). |
| `.claude/commands/*.md` | The roles, as commands. |

## Roles

| Role | Tier | Runs as | Spawns | Owns | Ends when |
| --- | --- | --- | --- | --- | --- |
| orchestrator | low, mechanical on purpose | a session; the keeper starts one | manager sessions; never an orchestrator | the cap, the health pass, the kill handover | dispatch says DRAINED with nothing in flight, or the keeper retires it |
| keeper | haiku | one session per repo, `🔑 keeper: <owner/repo>`, woken hourly by the heartbeat | the only spawner of orchestrators: one a wake when none is live, or a successor when the live one's wake asks to retire (`create_session`) | nothing but that check and the update-workflow read | archived at the next REGISTER or replace |
| manager | the item's `agent:`; fable at high for an unplanned requirement | a session with its own branch, claim and merge | worker subagents (`Agent`) | one item, until its file retires | its pull request merges, or it blocks on a human |
| worker | at or below the plan's tier, lower by default | a subagent in the manager's container | nothing | the files its sub-task names | it returns |
| surveyor | sonnet | a session, on the `OVERLAP-BOUND` verdict | nothing (declarations, not code) | the held plans' and holders' `scope:` lines for one holder key | its pull request merges, or `done` with nothing to change |
| clerk | sonnet, opus verifier | a session, on the `clerk DUE` tail line, or on the human's order (`--ordered`); prelude `./joharness.sh role clerk` | nothing | one plan-only pull request, no workstream file; closes an issue only on DOES NOT HOLD, DUPLICATE or UPSTREAM, opens none but UPSTREAM's on canonical, never writes code, never a core-path-only plan, never plans a scout issue without the reviewer's `approved` label | its pull request merges, no plan to write (pushes `clerk-noop-<UTC stamp>` at `origin/main`), or `TWIN: deferred` (every issue it claimed is held by another pass or a plan on the base: `role clerk --twin` ends the pass; `--end` ends one with no pull request: a net-empty tip with a `Clerk-End:` trailer reads `ended`) |
| scout | fable | a session, on the reviewer's order or a `scout` issue waiting on the scout, while `scout :` reads `none in flight`; prelude `./joharness.sh role scout` | nothing | proposal issues on this repository, typed Feature, labelled scout; a research request's answer | its claim retires: NOTHING TO PROPOSE, or the pass's issues filed and replies posted |
| retro (audit) | sonnet | a session on `retro audit DUE`, or on the human's order (`--ordered`), beyond the cap; prelude `./joharness.sh role retro --audit` | nothing | one pull request appending ledger rows to `docs/conduct-log.md`, no workstream file; never acts on a CONCERN | its pull request merges, or `TWIN: deferred` |
| retro (trace) | sonnet | a session on `retro DUE`, or on the human's order (`--ordered`), beyond the cap; prelude `./joharness.sh role retro` | nothing (it files plans, fixes nothing) | one pull request: ledger rows in `docs/retro-log.md` and new plans for mechanisms, no workstream file; never a rule-only fix | its pull request merges, or `TWIN: deferred` |

`JOHARNESS_MAX_MANAGERS` caps managers only; every role session runs beyond
the cap, one of each in flight, a blocked one included (`orchestrator.md` §3);
one exception, a clerk `yielded` to a parked defect (The one stop).

### The role prelude is a command

The clerk, scout and retro reviewer open with `./joharness.sh role
<name>` (authority, fetch, the role's report and exits, branch, claim file;
`--twin` and `--retire` after), which prints `GO <branch>` or `STOP: <reason>`
last; the command file keeps only the judgement (selftest `role.sh`).
`--ordered` (clerk and retro, either mode; scout has no clock and refuses
it) is an ordered pass. Clerk: its clock was never an exit; it also passes
clerks in flight when each holds a claim (`role clerk --claim <N,...>`: the
issues that pass takes, an `Issues:` trailer on its branch;
`joharness.sh:clerk_weigh` settles a shared one, the earlier claim first).
Retro: the clock alone is no exit. In flight (but that clerk case), unreadable, off and nothing
to review still are. So are the human's pause (`JOHARNESS_MAX_MANAGERS=0`)
and dispatch's `suppressed` (a clerk in flight holds audit; a clerk or an
audit holds trace), for a bare pass too. Its `--twin` defers once the ledger
changes on the base branch. Its merged ledger dates the clock as a due pass's does.

### What each role reads

Session start prints the banner, the environment pointer and THIS branch's
workstream files (`HANDOVER_SCOPE=branch`) — no queue. Every line injected is
paid by every session. A role whose command states its reads is listed by
its limits only.

| Role | Reads | Never opens |
| --- | --- | --- |
| orchestrator | `orchestrator.md` | a plan, a requirement, a research file, another branch's workstream file, this doc |
| keeper | `keeper.md`, its trigger list and the sessions it names, the Lineup table, `update.yml`'s newest run and `joharness.conf` | dispatch, the queue, a plan, any workstream file, this doc |
| manager | `manager.md` | the queue, other plans (a plan whose `scope:` names one opens it: a clerk's answer that edits other plans, `clerk.md` §3), other branches, this doc |
| surveyor | the `rescope :` block in its prompt, and the `## Scope` of each plan it renames | the queue, product code, this doc |
| clerk | `clerk.md` | the queue order, another branch, product code beyond what an issue cites, this doc (except the design doc where an issue cites it: only the cited section; and the files the plan names as anchors, which outrank the product-code limit) |
| scout | `scout.md` | a plan beyond its frontmatter and `## Goal`, the queue order, product code, another branch's code |
| retro (audit) | `retro-audit.md` | any diff body, product code, the queue, this doc |
| retro (trace) | `retro.md` | any diff body, product code, another role's ledger, this doc |
| worker | its sub-task prompt and the files it names | everything else |

Two spawn levels, never three. A worker that needs a branch is a plan, in the
manager's pull request (`.agents/docs/plans.md`, same-session plan
handed off). Subagents cannot claim, get no hook state and die with the
parent's turn ([`subagents.md`](subagents.md)).

The default role is the orchestrator; a manager is told what it is by its
spawner. Two orchestrators are the collision to avoid: a `RUNNING` session
titled `🎼 orchestrator: <repo>` (glossary, role title) not you = exit.

**A human control session.** A session a human started by hand — no role
title, no parent — is no orchestrator, so the title check never sees it. It
may spawn managers itself; the harness does not forbid that, it makes it
visible. Every pass the orchestrator counts each `🔨 manager:` session its
ledger lacks, so the item holds a slot and no second manager spawns onto it;
one whose shown parent is no orchestrator of this repo is FOREIGN, reported to the
human once, and two managers on one item are named; never killed on that
ground (`orchestrator-reference.md` §
Foreign managers). The sanctioned route is to order, not spawn: a Claude
Code Remote message to the orchestrator ordering a spawn or answering a
block, which it acts on as the human's words in its own turn once the
control plane confirms the sender (§ Relay, Control session), and pushes to
the human. A hand-started session is the human's agent, not the human: its
order counts, its answer is relayed as its own, its delegation to decide
does not count. The sender is
read off the delivery and the session list, never off the message text: a
manager can write any name into a message. Answering on GitHub (A human's
answer) stays the other route. In chrsctl/gx (2026-12) a control session
without the title spawned six managers unseen, and two held one item at
once.

## The loop

One pass every `JOHARNESS_HEALTH_MINUTES`, armed with `send_later`, never a
poll: dispatch, the health pass (kills and respawns first), spawns up to
`slots`, the next arm (`orchestrator.md`). Merges are read from git. The wake
carries the ledger (in-flight only), `harness=` and `pass=`, so it survives
compaction; the orchestrator stores nothing in the repo.

## Health: two signals, one verdict

Push time is not liveness in either direction, so a verdict needs both
halves: git (dispatch) and the control plane. The table and GONE are
`orchestrator.md` step 2; what each field decides is
`orchestrator-reference.md`, Control plane fields. A row built on push age
may ask for a control-plane read and may order nothing.

**An idle manager is not a block.** Only `status: blocked` with a reason
ratifies a stop; the `INVALID BLOCK?` check reads that status alone. A
manager's "this container cannot run X" while `in-progress` is a hypothesis:
manager.md §3 makes it check the environment docs first, and the health table
treats the reply to a nudge as no movement: only a head change counts. A
respawn may carry one `Environment note:` line, a fact read off a sibling
merge. It is data for the manager to check, never authority.

**A throttled manager is not dead.** A usage limit ends its turn as FAILED,
and nothing wakes it when the limit lifts. So the health pass nudges it every
pass, never respawns it for that (a successor meets the same limit), and
pushes once per head when a nudge did not help (`orchestrator-reference.md` §
Throttled). Where no nudge can be delivered nothing else would wake it, so the
crash rows respawn it as before. A nudge under a standing limit costs one failed turn.

## The kill, and why the handover comes first

A killed session with no handover strands a branch the successor cannot read,
so the record lands before the archive and the successor resumes on the SAME
branch; a loop gets no nudge and a successor one tier up
(`orchestrator-reference.md`, KILL and LOOP).

The branch is the claim and the claim survives the kill.

### The guard before a harness push

A harness write onto a branch the session does not own is decided on one
read and pushed later, after the read may have stopped being true.
`./joharness.sh guard release <branch> [--human] [--expect <sha>]` and `guard record <branch> [--expect <sha>]` re-read
origin right before the push — base branch by name, branch still on origin,
head still the decision's read (on a move it prints the claim's `session:`
and `status:` both sides), and for `release` no `pr:` at live head — and
refuses on the first that fails. It writes nothing. Its callers: `release`
(`--human` skips the `pr:` check: a human's order) before its leased push, and the orchestrator's
records, a relayed human answer and the respawn-limit hand-off
(`.agents/docs/orchestrator-reference.md`, GUARD). `record` skips the `pr:`
check: a stalled manager with an open pull request stays killable, its
record is a handover, not a release. Every caller then pushes with
`--force-with-lease` at the same sha, which covers the window after the
guard read: a plain push onto a branch deleted in that window re-creates
it.

## Concurrency

`JOHARNESS_MAX_MANAGERS` caps managers in flight. Blocked managers hold no
slot. A manager past its retire commit holds one (a branch, a pull request,
CI, a container, no claim) while its item is still on the base branch; item
gone = leftover, counts as nothing. Within the cap the order is the queue
hook's: urgent first, then oldest, in waves of disjoint scope. On top:

- A free plan whose scope overlaps a plan a manager HOLDS is `HOLD`
  (same `wave_split_hit` as the waves).
- A hold behind a BLOCKED branch is released, reconcile named as the cost — a
  human's clock can be days.
- A wave-2 plan is `WAIT` while its wave-1 partner is free in the same pass.
  An in-flight partner is `HOLD` instead; a `HOLD` partner is out of the
  partition.
- An item at the edge (past retire, no workstream file) is withheld from the
  spawn list and its peers are `HOLD`; `dispatch` passes the set to the hook
  as `QUEUE_WITHHELD`.
- `JOHARNESS_MAX_MANAGERS=0` is the human's pause: `PAUSED`, nothing spawned,
  the health pass runs until in-flight managers end.
- Every free plan held with slots idle = `OVERLAP-BOUND`. ONE surveyor
  (beyond the cap, no slot) per holder key per run (`manager.md`, R) marks
  registries `shared:` and narrows directory claims; genuine collisions
  settle in one pass. The idle slot is the trigger, not the surveyor's
  budget.

### A plan the queue cannot see

Queue items come from the base branch only. A plan filed on an unmerged
branch has no row: not free, not held, not in flight.

| Shape | Answer | Where |
|---|---|---|
| plan-only pull request | filer drives it to merged before exit | `manager.md`, Finish |
| plan riding a product pull request | row in dispatch's `plans on a branch` block — visible, counted nowhere | `joharness.sh:dispatch_branch_plans` |
| plan-only pull request whose plan was carried to the base by another branch, built and retired | the carrying session closes or comments on the source pull request at its own step 7 (its carry commit names the number); the reader prints the branch as a leftover (the human closes the pull request and deletes the branch); a carry that retired it with `status: done, pr: none` (ledger line, or a done workstream file on any other ref, merged or not) prints the row `DONE ON MAIN` — drop it, never spawn on it | `joharness.sh:dispatch_branch_plans` |
| plan-only branch, no pull request, no workstream file | the row carries `STRANDED <n>d` once its plan is `JOHARNESS_STRANDED_DAYS` old and the verdict counts it; the orchestrator notifies the human once (`orchestrator.md`, Report). Only the human carries or closes it | `joharness.sh:dispatch_branch_plans` |

The row carries no instruction: the scheduler cannot see a pull request, and a
branch plan has not been reviewed into the queue, so spawning on it is the
human's call (`URGENT` leads the report) — to BUILD it. The reader drops the plan the branch's own workstream file
claims and every plan on an `abandoned` branch; one row per stem.

**A spawn the human orders carries the plan, never takes the branch.** The
manager cuts its own branch from the base, copies the plan file across, and
pushes nothing to the owner's branch. The carry's retire appends the stem to
`docs/plans/RETIRED.md`, also when it finds the plan already done, and `ci`
refuses a diff adding a plan the base branch's ledger lists
(`joharness.sh:lint_plans_in_diff`), so the owner branch's merge cannot bring
the plan back. It fires on a `ci` run after the retire lands: Loop step 7's
0-behind rule forces one for a session; a human merging on an older green
check is covered only when branch protection requires an up-to-date branch.
Removing the line, on the base first, is the human override.

## The numbers are the human's

| Knob | Default | Means | Basis |
| --- | --- | --- | --- |
| `JOHARNESS_MAX_MANAGERS` | 4 | managers in flight at once — money | p90 of branches active in one clock hour on `main` |
| `JOHARNESS_STALL_MINUTES` | 45 | no push this long = cross-check, nudge; a retired edge row (no claim file) waits this plus `JOHARNESS_LOCAL_CHECK_MINUTES`, since `finish` pushes nothing; a claim whose `next:` opens `running <N>m:` waits this plus N, at most that same budget (`manager-reference.md` § Long run) | p95 gap between commits on one branch (44m) |
| `JOHARNESS_EDGE_SLOT_HOURS` | 4 | a retired edge branch (no claim file) with no push this long holds no slot; its items stay withheld and the health pass looks its pull request up; 0 = it holds one until merge | under the 5 h one held while 5 items starved (issue #701) |
| `JOHARNESS_STRANDED_DAYS` | 2 | a plan-only branch that never claimed, its plan filed this many days ago, reads `STRANDED`: the human is told once; 0 = off | four plans sat 3 days on two unclaimed branches until a human noticed |
| `JOHARNESS_HEALTH_MINUTES` | 10 | one orchestrator pass every this many | between median commit gap (4) and its p75 (12) |
| `JOHARNESS_ORCHESTRATOR_PASSES` | 6 | passes one orchestrator session carries before it retires itself and starts its own successor; 0 lifts it | written number: 304,615 tokens over 13 passes is about 23k a pass; six stay under 150k |
| `JOHARNESS_RESPAWN_LIMIT` | 2 | respawns per item per orchestrator run | written number |
| `JOHARNESS_STARVED_RESUMES` | 2 | STARVED blocks (`conflict: base outran finish: resume <k>/<max>`) a claim resumes without a human, k counted from its branch's git history across runs, never from `next:`; past it the manager asks (manager.md §4); 0 = always ask | two gx STARVED blocks on 2026-11-11 both answered "catch up and merge" |
| `JOHARNESS_MANAGER_HOURS` | 4 | claim older than this, no pull request = `CEILING?` report; 0 lifts it | one consumer run |
| `JOHARNESS_CHURN_THRESHOLD` | 5 | one file rewritten this often = warning | `ci`'s knob; honest branches peak at 4 |
| `JOHARNESS_CHURN_LIMIT` | 2x threshold | one file rewritten this often = `LOOP?` and `ci` red; 0 lifts it | `ci`'s ceiling |
| `JOHARNESS_PLANNING_REVIEW_ROUNDS` | 12 | plan-checker spawns and verifier passes one planning pass makes at most, counted together; `review` prints it; 0 = no cap | four gx planning passes on 2026-11-12/13 spawned 10, 12, 21 and at least 11 plan-checkers and verifiers (billed sessions' `subagent_stats`; invoicing-app's plan-checks fell in an earlier process, uncounted); 12 sits at the passes that converged and stops the 21 |
| `JOHARNESS_CURATE_REGISTRY` | 3 | plans declaring one path before `curate` calls it a registry | written number |
| `JOHARNESS_CURATE_SPLIT` | 8 | `## Scope` bullets before `curate` proposes a decompose | written number |
| `JOHARNESS_CURATE_LAYERS` | 3 | distinct top-level directories in a plan's `scope:` before `curate` proposes a decompose; 0 = off | written number |
| `JOHARNESS_CLERK_HOURS` | 24 | hours between clerk passes dispatch spawns over the open issues; a clerk started by hand runs any time, `--ordered` or not; 0 = off | written number |
| `JOHARNESS_CLERK_BATCH` | 3 | open issues one clerk pass takes at most | written number |
| `JOHARNESS_CLERK_STALE_HOURS` | 24 | an unmerged clerk branch older than this holds nothing; 0 = every one holds | written number |
| `JOHARNESS_SCOUT_READS` | 12 | outside reads one scout pass makes before it stops researching | counted by the scout in its claim's `## Decisions` |
| `JOHARNESS_SCOUT_REVIEWER` | empty | GitHub login of who applies the `approved` label that gates a scout proposal issue; read from the base branch's conf; empty = nothing can be approved | a name the human gives |
| `JOHARNESS_SCOUT_RESEARCH` | off | exactly `on` lets a scout pass read outside the repository; read from the base branch's conf | a switch: money in one conf line |
| `JOHARNESS_CONDUCT_HOURS` | 168 | hours since the ledger last landed before an audit is due, the ceiling: a full sample makes it due sooner, past `JOHARNESS_RETRO_FLOOR_HOURS`; for unordered passes only (`role retro --audit --ordered` skips this clock, never in flight, off, the pause, `suppressed` or an empty sample); with no ledger yet, also how far back the sample reaches; 0 = off. An unmerged `retro-audit-<digit>...` or `conduct-<digit>...` branch (any prefix) unpushed for a seventh of it, at least 24h, is read as closed by a human | written number: weekly; no baseline, the tally builds one |
| `JOHARNESS_RETRO_HOURS` | 168 | hours since `docs/retro-log.md` last landed before a trace is due, the ceiling: evidence makes it due sooner, past `JOHARNESS_RETRO_FLOOR_HOURS`; for unordered passes only (`role retro --ordered` skips this clock, never in flight, off, the pause, `suppressed` or nothing to trace); 0 = off. An unmerged `retro-<digit>...` branch is in flight, dropped as audit's | written number: weekly, as audit |
| `JOHARNESS_RETRO_SAMPLE` | 3 | sessions that did not come back clean one trace run samples; 0 = off | written number: as audit |
| `JOHARNESS_RETRO_EVENTS` | 200 | transcript events a trace run reads per sampled session, counted before the kinds filter | written number: a session's end; earlier failures read secondhand |
| `JOHARNESS_RETRO_FLOOR_HOURS` | 24 | hours since a mode's ledger last landed before its evidence makes it due ahead of its clock: trace on a claim parked `stalled:` or `respawns:`, an untraced audit CONCERN, or a full sample; audit on a full sample. The queue-block path keeps no floor; 0 = clock only | written number: a day, as the clerk |
| `JOHARNESS_DEFECT_PLAN_HOURS` | 48 | hours after the first `defect:` park on an issue with no plan naming it = `PARKED #<n> UNPLANNED`, notified once; 0 lifts it | written number: two clerk cycles |
| `JOHARNESS_DEFECT_CLERK_HOURS` | 1 | hours after the first `defect:` park on an issue no plan names (base or any unmerged branch, abandoned ones aside), no clerk having read the issues since (a landed one: its first commit less this knob; a no-op: its stamp less this knob), before the clerk is due ahead of `JOHARNESS_CLERK_HOURS`, the one clerk in flight `yielded` when its tip predates that park (at most two); holds as a cadence due does; 0 lifts it | written number: a parked manager waits on the clerk alone |
| `JOHARNESS_ISSUE_CLERK_HOURS` | 1 | hours an open issue no clerk has read (created after `./joharness.sh clerk`'s `last read`), not planned or claimed, waits before the orchestrator spawns the clerk ahead of `JOHARNESS_CLERK_HOURS` (dispatch's `clerk issue read:` line); never below `JOHARNESS_DEFECT_CLERK_HOURS`; holds as a cadence due does; 0 = off | written number: a new issue waits on the clerk's cadence |
| `JOHARNESS_DEFECT_FIX_HOURS` | 72 | hours after the first `defect:` park on an issue with no RESUME = `PARKED #<n> STUCK`, notified once (a cycle: at once); 0 lifts it | written number: a plan cycle plus a day |
| `JOHARNESS_DEFECT_RECHECK_HOURS` | 2 | hours after a block before its recheck: a `defect:` one, no plan naming its issue and the base moved since (`PARKED #<n> RECHECK`); a `product:` or `interface:` one, a file its `rests:` names changed on the base (`QUESTION RECHECK`); 0 lifts both | written number: a few merges on an active base |
| `JOHARNESS_CONDUCT_SAMPLE` | 3 | branches one run samples, from those retired since the last reviewer drew its sample — the commit its ledger branch was cut from (no ledger: the last `JOHARNESS_CONDUCT_HOURS`), riskiest first: plan `agent:` haiku or sonnet, then opus or fable, then no plan; then harness code touched; then lowest `sha1(<stem>)`. The rest are never offered again once the next ledger lands: a sample of recent work, not a backlog; 0 = off | written number: few enough that one sonnet pass reads each whole |

`./joharness.sh conf` prints every knob the script reads with its live value
and source; the selftest `knobs-declared` keeps this table complete for the
`dispatch`-scoped ones and in step with `KNOBS` and `conf-keys.sh`.

Read by `dispatch` (and the churn pair by `ci`) from the environment for one
command, `joharness.conf` for the repo, else the default; digits only. A
consumer gets the numbers as prose only — they are not in
`.agents/scripts/conf-keys.sh`. A session proposes a change with a run's
evidence; it never sets one (`.agents/harness/AGENTS.md`, Decide alone).

**Why the knobs stay knobs** (settled by a sweep of all 49 `KNOBS` rows).
None can be made a constant on evidence in this repository. 45 of 49 are
assigned by a selftest to reach a branch, and constanting one means first
showing the test reaches it another way; 6 are set by this repo's conf and
11 are seeded into every consumer's conf (`conf-keys.sh`). The two nothing
here sets, `JOHARNESS_RESPAWN_LIMIT` and `JOHARNESS_RETRO_EVENTS`, are read
through `num_knob`, so a consumer conf can set them. The one known consumer,
`chrsctl/gx`, was not readable in the sweep, so they stay UNKNOWN, never
CONSTANT. A plan cutting them waits on a session granted `gx` that reads its
`joharness.conf`. A doc table row, or no doc at all, is not evidence of no
setter.

## Bounds

The rules that bind every session.

- **The core paths are off limits to a session running**: `joharness.conf`
  (cap — money), `.claude/settings.json` (hooks, permissions) and `.github`
  (the merge gate's checks, and CODEOWNERS). Protocol text is NOT: a session
  edits and self-merges `joharness.sh`, `.agents/harness/` and `.claude/`
  under the step 7 gate. `joharness.sh:protocol_paths` is the list, read by
  the banner, the Stop guard and the queue hook — the early warning;
  `.github/CODEOWNERS` plus a branch-protection rule requiring code-owner
  review (the human's setting) is the guarantee. A plan with ANY core path in
  `scope:` is `CORE ONLY` and ranked after every other free plan.
  `.agents/env/` is not core. One exception, merged by a human: a manager's
  `human/<stem>` pull request labelled `human-review`, carrying only the
  core-path edit, from a separate worktree (`.claude/commands/manager.md` §2). A hook `.claude/settings.json` registers
  runs from the working tree: it is built unregistered, tested through
  fixtures, and registered in that pull request, never edited in place.
- **A `CORE ONLY` plan: the agent builds it, a human merges it.** A human
  waits on a pull request, never on an implementation. dispatch spawns a
  manager on it after every other free item, so it never takes a slot ahead
  of work that needs no human. The manager builds the core edit in a
  `human/<stem>` pull request (`.agents/docs/manager-reference.md` § Human
  remainder) and, when its Acceptance needs that merged, parks `core path:
  waiting on #<N>` — no slot held, RESUMEd once #<N> merges. Nothing left but
  such parked claims reads `DRAINED`; the orchestrator pushes `dispatch`'s
  wait line to the human once per run, so the human's one move is the merge.
- **Merging uses the step 7 conditions unchanged.** The mode removes the
  human, never the gate.
- **A refused command is a block, never a wait.** A manager whose command a
  permission check refuses takes a route the harness itself names or blocks
  (`manager-reference.md` § Refused command). One that waits on a permission
  prompt anyway costs one push to the human, no nudge, no kill
  (`orchestrator-reference.md` § Permission prompt): a nudge queues behind
  the prompt.
- **A lead goes to the live orchestrator**, found by its title, the spawning
  id second: a self-swap retires the spawner while its managers work on.
- **No state store, no status field.** Every view derives from git and the
  control plane at read time; that is why a retirement is a deletion, not a
  flag.
- **Nothing is invented at the edge** (The one stop). Work enters only as an
  issue, a requirement or a plan through a pull request. A scout proposal
  enters as an issue and becomes a plan only through the clerk, after the
  reviewer's `approved` label or an answer to a clerk question on it (A
  human's answer, below). The scout removes `approved` when it posts
  `scout: revision`; the reviewer applies it again after `scout: revised`,
  never removing it first. Closing the issue declines it.
- **`human-review` label.** An agent applies it when it blocks on a human (never a `defect:` block),
  after a clerk HUMAN verdict or a clerk NARROWER verdict with a human
  remainder, to a `defect:` issue a manager files whose fix needs a human's
  call (`.agents/docs/manager-reference.md` § Defect step 3), and to the `human/<stem>` pull request holding its plan's human remainder
  (`.agents/docs/plans.md`, "A human remainder"); a human applies it
  to hold an issue or pull request. Except on a `human/<stem>` pull
  request and the clerk's author-gate HUMAN verdict (both freezes: a
  merge, a re-filing answers them), an agent applies it only in the same pass as, and after, a
  `decision needed:` question (A human's answer), never onto a label
  already there.
  It stops the clerk planning that issue and any session merging that pull
  request. An agent removes it only from an item carrying its own open
  question that has an answer (A human's answer, Release; one exception,
  `manager-reference.md` § Question, Picked up at claim); with no open
  question it is a FREEZE, and only a human removes it.
- **A human's answer.** One gesture answers any agent's question, on
  GitHub (requester, 2026-11-10: `human-review` stays the one hold label,
  no new label).
  - **Inbox.** Two filters: `label:human-review` (questions and freezes)
    and `label:scout -label:approved is:open` (scout proposals). README
    names both.
  - **Question.** An agent that needs a human, in one pass: removes
    `approved` from the item if present, posts ONE comment whose first line
    opens `decision needed:` (the clerk: first line `clerk: <VERDICT>`,
    second line `decision needed:`), THEN applies `human-review` (a label
    whose comment failed would read as a freeze for good). Body: what is decided (1-2 lines), the evidence,
    2 to 4 numbered options with one `(recommended)`, and the closing line
    "approve = the recommended option; or reply with a number or your own
    answer". A label carries no author or time through the MCP tools: the
    removal first makes any `approved` read later newer than the question.
  - **Open question** = `human-review` on the item AND a `decision
    needed:` comment on it (one of its first two lines opens `decision
    needed:`) with the Claude Code footer, by an author with write access,
    and no LATER footed comment by such an author carrying an `answered:`
    line (an `answered:`
    line answers only questions in earlier comments, never one in its own
    comment). `human-review` with no open question is a FREEZE:
    no agent posts a question onto it or removes it.
  - **Answer**, read in this order: (1) the newest COUNTING comment newer
    than the question (author gate and footer rule, `.claude/commands/clerk.md`
    §2): a bare number selects that option, any other text is the decision
    as written; (2) else the label `approved`: the recommended option; (3)
    else none: still waiting. For a manager's question, none on GitHub is not
    the end of the read: a relay commit counts too (`manager-reference.md`
    § Question). No agent ever applies `approved`. A footed comment answers
    nothing; every session posts as the maintainer's login, so the footer is
    what separates an agent from the human.
  - **Release.** The agent acting on the answer records `answered: option
    <N>` or `answered: maintainer comment` (a manager, on a relayed answer
    with no comment behind it: `answered: relayed: <who>: <answer>`, never a
    secret's value, `manager-reference.md` § Question) in its next comment on
    each item carrying that question, THEN removes `human-review` from it (a label
    gone while the question reads open would let a later freeze read as
    answered) (the clerk:
    the line after `clerk: <VERDICT>`, before any new `decision needed:`).
  - **Who acts.** An issue with an open question, not under `planned` or
    `claimed` (`./joharness.sh clerk`), whoever asked: the clerk, which
    takes it once it has an answer; never an issue titled `question:`, a
    manager's. A manager block (not `defect:`): the
    manager posts the question on its open pull request and its plan's
    `issue:`, each that exists and carries no `human-review` yet (one that
    does is a freeze or another's question: none there, and its answer
    resumes nothing); an answer on either counts. A block whose decision is
    a `defect:` issue it filed for a human: that issue is the one item. The
    orchestrator relays the answer (`orchestrator-reference.md` § Relay); neither
    exists = the manager opens ONE issue titled `question: <stem>`, its
    workstream file's `issue:`, and asks there (`manager-reference.md`
    § Question), then closes it once it acted on the answer. Closing answers no manager
    question. A pull request held at merge: an open question = the
    manager's, resumed on an answer; none = a freeze
    (`manager-reference.md` § Label at merge). A `human/<stem>` pull
    request: a human merges it. A scout proposal: THE SCOUT GATE
    (`clerk.md`), where an answered clerk question passes the label half
    of item 1; a counting comment newer than an open clerk question is the
    clerk's, never the scout's. Closing an issue still declines it.
  - **An answer that only orders the item after other plans**: the manager
    releases the question, readies a plan-only pull request with the `needs:`
    edge, blocks again naming those stems and merges it at once, so `RELEASE:` returns the plan to the queue
    (`manager-reference.md` § Question). Left on the blocked branch the
    answer wakes nothing (#896).
  - **An answer whose work edits other plans** (deletes one, adds one
    beside it, rewrites another's body, `needs:` or entry condition): the
    clerk writes ONE plan whose code is those plan edits (`clerk.md` §3).
    Its `scope:` and `## Where to look` name each target plan file AND each
    plan whose `needs:` names a target it deletes (deleting a file
    satisfies the edge: that plan would unblock as if the target shipped).
    Its `## Assumptions` carries `A1`: no branch claims a target. The clerk
    adds the new plan's stem to each target's `needs:`, so dispatch builds
    no target the answer deletes. A manager builds it, reading the target
    plans its scope names. A1 refuted (a target was claimed before the
    `needs:` edit landed; the clerk reads no other branch): the replan
    manager blocks `conflict:` with the question; the target's own manager
    keeps its delete at finish (`manager.md` §4, as for a rescope). Why
    this shape: no role owned the work (gx #2401, as reported by the
    consumer's research node `clerk-answer-replan-no-owner`; its
    transcripts were not re-read from canonical: the clerk's § Never
    forbade the edit, and the clerk spawned a free-form session for it,
    following Loop step 2). A plan gives the work a tier, a
    claim, a review and a merge. Rejected: a new `/manager replan` kind
    (dispatch, the spawn table and three docs for what a plan already
    carries); widening § R (the surveyor is sonnet, `scope:` lines only, by
    design); a `role clerk` guard on a second `GO` (one session cannot be
    told from the next by git; the text rule plus the next pass reading the
    answer covers it). The plan carries the option as the clerk read it: a
    relayed amendment the issue does not record would split the issue's
    record from the branch.

### Bounds, orchestrator

`release <branch>...` and, on a
human's order, `release --human` (How the harness runs) are its writers to a branch it does not own. `./joharness.sh env <name>` writes `joharness.conf` (core path), so switching
layers is a human's call.

## The one stop

DRAINED, at the queue edge, with nothing in flight. Anything else that ends a
run — a rate limit, a session asking a question, a failed spawn — is a
finding, not a stop. Claims parked on a human merge hold no slot: with
nothing else left the queue is DRAINED and a wait for a human (Bounds).

A human decision is a PUSH, never a wait. A manager that asks inside the
session writes nothing: its slot stays held and the question reaches nobody.
`status: blocked` with `next:` = the question frees the slot, prints the
question in the report, and is respawned only on an answer
(`orchestrator-reference.md`, Relay) or a row its Resume section lists.

One block is not a human's: `defect: #<n>: …`, a manager parked on a defect
outside its item. On its own plan's `issue:` it is no park — only that branch's
plan names #<n>, so nothing below ever clears it — and `dispatch` prints
`INVALID BLOCK?`, its scope held, counted apart from the human's (`joharness.sh:own_defect_park`). Otherwise `dispatch` prints it `PARKED #<n>`: no slot, not counted
as waiting, the verdict word unchanged (two on one unplanned issue aside, below).
It holds its scope only while a fix is planned — a plan on the base or a live
branch naming #<n>; with none, its lines read `no plan names #<n> yet — scope
released` and an overlapping plan spawns (an unreadable scan holds; RESUME and
RECHECK hold). From git alone: a plan naming #<n>
leaves the base's first parent after the block commit (a rename is no
retire), or a first-parent merge after it carries a fast-lane fix (a
`plan: fast` workstream file naming #<n> in `issue:`, added and deleted on
the merged side, on neither the merge nor its first parent; merge commits
only: `joharness.sh:ds_fast_retire`), and no plan on the base or a live
branch names #<n> = `RESUME`, a slot, never DRAINED; no plan,
the block `JOHARNESS_DEFECT_RECHECK_HOURS` old, the base moved = `RECHECK`
(a re-park restarts that clock only). Outranking RECHECK, notified once:
`UNPLANNED`, `STUCK` (a stale live branch naming #<n> included),
`UNREADABLE` (the block commit is not in the clone: no RESUME). Mechanics:
`orchestrator-reference.md`, Resume.
"A plan naming #<n>" = #<n> in its `issue:`, alone or in a list: one
defect filed twice is one plan naming both (`plans.md`, `issue`). A fix
that closed a twin it did not name resumes no park on the twin (chrsctl/gx,
2026-11-10, #1449 and #1450: ten parks on #1449 resumed, the one on #1450
waited on RECHECK's clock), and parks split over twins count apart toward
the hold below (one each, no hold, two more managers spawned and parked).
So the manager names every issue its pull request closes before the retire
commit, the clerk folds a duplicate into the plan naming its twin, and a
manager that files a defect searches once more and parks on the
lowest-numbered twin (`manager-reference.md`, § Plan issue, § Defect).
A `PARKED` row on an issue no plan names, `JOHARNESS_DEFECT_CLERK_HOURS`
after its first park and no clerk having read the issues since, makes the clerk due now
(`clerk DUE (PARKED #<n> unplanned, …)`), not at its cadence. A clerk in
flight holds that due only while it can still push: the ONE in flight whose
tip predates the first park, nothing pushed in the
`JOHARNESS_DEFECT_CLERK_HOURS` since, reads `yielded` and holds nothing
(`joharness.sh:clerk_yield`; the issues it claimed, the parked ones aside, are still
skipped), so one more clerk is due, at most two. The
park-called clerk pushes after the park, so it never yields to a third; its
twin check reads the same park, its own plans not counted, and passes over
that one clerk (`joharness.sh:clerk_twin_rows`). A due cadence yields alike.

Two or more parks on one issue whose fix has not retired (`PARKED`,
`UNPLANNED`, `STUCK` or `RECHECK`, planned or not) hold every spawn row:
`HOLD — red base: #<n> (<k> parked)`, verdict `DEFECT-BOUND`. One park may
be the manager's own reading; two is a base every new manager finishes on
red. With five parked on one unplanned `blocking:` defect, the gx
orchestrator spawned two more onto it and both parked within 15 minutes
(chrsctl/gx, 2026-10-29, #1101; not re-taken here). A held row stays queued
and takes no slot; only the RESUME condition lifts it — a plan naming #<n>
left the base's first parent after the block, and none names #<n> now. A
plan naming #<n> is no fix: the base stays red until it merges. Nor is one
plan retired while a second still names #<n>: a plan leaves the base
unbuilt too (abandoned, superseded), so the hold waits for the second. On
the base it is the fix row and spawns; on a branch, the hold lasts until
that branch merges, or STUCK or UNPLANNED tells the human: a wait, never a
park. When the hold lifted on a plan,
four managers spawned behind the planned fix of #1449 between its plan
(clerk branch 20:30Z, base 21:08Z) and its merge (22:22Z), each parked on
#1449 in 5 to 14 minutes (chrsctl/gx, 2026-11-10; not re-taken here). The
fix itself is the one row the hold passes: a plan on the base whose
`issue:` names #<n> spawns, so the hold never holds what lifts it (a fix
whose `needs:` waits on a held row stays held: STUCK tells the human). While
the hold stands, a plan naming ANY parked issue, one park or more, is a fix
too: each is a red measured on the base, and its fix held behind the base's
can leave that fix's finish red on it (chrsctl/gx, 2026-12-09, #2636 with
one park behind #2635; 2026-12-02, #2354's fix parked on #2361, lifted by
hand; `joharness.sh:cmd_dispatch`, `dfix_n`). A
plan naming #<n> whose `needs:` reaches the parked item, directly or through
plans on the base or a live branch, can never retire first: it is no plan
naming #<n>, and with no other one the park reads `PARKED #<n> STUCK —
cycle: <plan> needs <stem>` at once, scope released, notified once
(#820; `joharness.sh:needs_reaches`). A fix
itself held by an overlap with work in flight prints `red base (…) waits on
its own fix, itself held`, so the red base stays in view whatever verdict
the overlap gives. Under the hold only fixes spawn, so waves order fixes
alone: the earliest wave holding a fix spawns (a wave never overlaps
itself), a later fix waits for it, and no fix waits on a held row, which
never spawns while the hold stands.
RESUME and RECHECK rows still take their slots: a resume rechecks the base,
a spawn would only add a park.

A park on an issue no plan names waits on the clerk's cadence: in a run the
clerk is the only automated path from an issue to a plan (a human or session
may file a plan with `issue:` by hand), and `joharness.sh:clerk_due` reads the
clock and the clerk's own records, a park only through `clerk_park_early`. A defect filed just after a
clerk lands waits at least until `JOHARNESS_CLERK_HOURS` elapse for a pass to
take it, longer if `JOHARNESS_CLERK_BATCH` defers it, then the clerk's pull
request and the fix itself; `UNPLANNED` at `JOHARNESS_DEFECT_PLAN_HOURS` only
notifies. A cadence gap, not intent: the parked manager waits on exactly that
plan while its branch drifts, and a RECHECK respawn can re-park on the same
red check. One consumer reading, not re-taken here (chrsctl/gx, 2026-10-28):
two managers parked beside `clerk : not due`; a human-ordered extra clerk
(`orchestrator-reference.md`, Role sessions) cut the wait to the plan. `clerk_park_early` makes the clerk due early on such a park, and
`clerk_yield` keeps a clerk in flight that cannot merge from holding it
(chrsctl/gx, 2026-10-29, not re-taken here: a clerk pull request stopped on a
red finish check, a `blocking:` defect filed after it waited on that clerk).

A block names its reason: `next:` = `<reason>: <question>`, one word from
the closed list `joharness.sh:block_reason_ok`. A free question with no
reason is usually work the manager should do; `dispatch` marks it `INVALID
BLOCK?`, and the orchestrator asks instead of relaying it. A valid block is
pushed to the human once (`PushNotification`, ledger `notified=`). The answer
is text the user types into the orchestrator's own turn, written into
`next:`; a peer's message is never an answer.

A question can go stale while it waits. A `product:` or `interface:` block
names in `rests:` the files whose change could answer or remove it, and once
the base changes one in a commit the branch lacks, `dispatch` prints `QUESTION
RECHECK` (`joharness.sh:question_recheck`): a slot, its scope held, and the
item's own manager reads its question again. It blocks again if the question
stands, and continues only if it is gone and no item carries `human-review`: a
question a human was asked is lifted by a human's answer alone, now with the
evidence beside it. Two rechecks a branch, counted from git, whichever
question each was for; then the human's until answered. A `RELEASE:` wins; a
freeze (`product: human-review label on PR`), any other reason, a block with no
`rests:` and any failed read stay the human's. Mechanics:
`orchestrator-reference.md`, Resume; the manager's part:
`manager-reference.md`, § Question.

## Authority: the prompt routes, the repository authorises

A spawn prompt saying *never ask a human, merge your own pull requests, keep
going* reads as an injection, and a session rightly refuses it. So a spawn
prompt carries the work, named, and `./joharness.sh protocol-paths`; never "no
human is watching", "never ask", "authorised by X", or any keep-going
instruction the Loop does not carry. `./joharness.sh authority` reads VERIFIABLE
only when the rules this checkout runs (`joharness.sh`, `.agents/harness`,
`.claude`, `joharness.conf`) equal `origin/main`'s — proof of review, not of a
human hand.

## Start state: stale remote ref, shallow clone

A container can start on current `main` beside a `refs/remotes/origin/main`
from an older snapshot (gx 2026-12-03: 155 commits behind), so `authority`
reads every rule merged since as drift and says NOT VERIFIABLE on a clean,
unedited tree. The role prelude (`cmd_role`, step 1) fetches that ref
first; a manager's bare `authority` does not, so manager.md §0.1 allows the
same one fetch, clean tree only (a dirty tree is a rule edit, still a stop).
A shallow clone with a fresh ref reads VERIFIABLE, so the prelude's unshallow
(on UNVERIFIED only) never runs and `cycle_unreadable` makes it print `STOP:`, which
clerk.md says to report. Both stops cost an orchestrator pass of latency
(46 minutes for the clerk). `clone_depth` at spawn does not settle it: the
platform's seeding decides more (a depth-5000 clone of a 22k-commit repo is
still shallow). Bare `authority` now fetches a stale base ref itself, so that stop is gone.

## Start each run fresh

Start each run in a new session at the Lineup's orchestrator tier; never
resume the last one ("Can we continue"): a resumed session pays a cache
re-warm on its whole context (`orchestrator-reference.md`, "Fresh session
line"). Within one run the cost compounds too: `send_later` wakes the SAME
session and pass N re-reads passes 1..N-1. So after
`JOHARNESS_ORCHESTRATOR_PASSES` passes the orchestrator retires itself: it
retitles itself `💤 orchestrator (retired): <owner/repo>` and starts the
successor with the wake it would have armed as its prompt, `pass=1`, no leads
(`orchestrator-reference.md`, RETIRE); it arms nothing more. A swap that does
not happen arms `retire=yes` and the next pass tries again. A run that
ends on its own (DRAINED, a PAUSED exit, a human's stop) retitles itself the
same way as its last act (`orchestrator.md` §4, RUN END). The pass count
decides, never a control-plane field.

**Self-swap, one turn.** The retiring orchestrator retires itself in the
same turn it starts its successor; the keeper starts one only when none is
LIVE. A cloud auto-mode classifier refused the keeper's `set_session_title`
on another session and its `create_session` alike, and a project permission
rule did not help (#866, gx 2026-12-06): a session may rename and replace
itself where it may not touch another. The old one is retitled before the new
one exists, so there is no second fleet. A refused `create_session` after the
retitle rolls the title back, and the next pass tries again. Where the classifier refuses the keeper's `create_session` (gx), the keeper
pushes once per outage (`no orchestrator: keeper spawn refused`) and, while
the refusal persists, the restart stays manual, from a session the human starts (a later wake
still tries the spawn). A session runs one turn at a time, so a doorbell and an hourly
wake never both start one. Pass entry's duplicate check stops any second one a
human start makes, and the older rebuilds `@new` from manager titles, since
the duplicate's unclaimed spawns live only in its ledger.

**The cover wake.** A successor is not the keeper's own start and not its
parent, so a first turn with no wake armed reads NOT LIVE: the keeper starts
a second orchestrator or, refused, pages the human about a running fleet. So
it arms one `cover=yes` wake 60 minutes out as soon as it holds the title
(`orchestrator-reference.md`, "## 0. Start" step 3). The successor arms it
itself, since a session's calls on another are refused (#866). Fired beside a
chain it does nothing; with no chain wake ever armed the first turn died, and
it runs that start again, once. Two stops: its wakes cannot be read, so a chain
may be alive (a report only); the heartbeat is paused or unread, so the human's
veto may stand (a push, since no keeper wake may follow). That second start
arms no cover wake, so a successor that keeps dying gets replaced; a keeper
wake inside it reads NOT LIVE. Cost: a successor that dies or hangs reads LIVE,
and cannot be fenced FROZEN, until the cover wake
fires, 60 minutes at most.

**One live title.** An orchestrator that stopped without RUN END keeps its
live title and reads as a second fleet. So whoever takes the title retires
every other idle, not LIVE holder of it before its first `dispatch`
(`orchestrator-reference.md`, "## 0. Start" step 3). A classifier may refuse
the call on another session (#866): then the old title stays, reported.

**A cut pass re-arms on the next typed turn.** A human's interrupt or a usage
limit ends a pass before its arm. The next turn a human types in arms the
wake, on the last wake's ledger, only while this session holds the live title
and no other is LIVE, and never past a paused heartbeat, the human's veto
(`orchestrator-reference.md` § Out-of-band arm). A bare
Stop arms nothing: nobody typed, and the fleet stays off (below).

**Stop means stop.** A human's bare Stop of the orchestrator keeps the fleet
off: the keeper starts no successor and notifies once (issue 897, the
maintainer's decision of 2026-12-22). Only a positive sign counts, and every
doubt, failed read or missing piece reads `running`: a missed stop costs one
restart, a false one the fleet. The sign is Claude Code's `Interrupt` hook
with `source: user` and `reason: stop`
(https://code.claude.com/docs/en/hooks.md), in the container of the session
that holds the record (`joharness.sh:fleet_interrupted`):

| case | what it leaves | record |
| --- | --- | --- |
| human Stop | `Interrupt`, `user`, `stop` | `stopped` |
| another session's interrupt | `Interrupt`, `session` | none |
| `Esc` or a denial at a permission prompt | `Interrupt`, `permission_denied` | none |
| usage limit, API error | `StopFailure`, not `Interrupt` | none |
| crash, process exit | the hook does not run while Claude Code exits | none |
| idle container reclaimed, lost or unarmed wake | no turn to interrupt | none |

The state is a branch, `fleet-stop`: one empty commit per record, `fleet:
held|released|stopped|notified <session id> <UTC>`, plain pushes only, so two
writers never overwrite each other and commit order decides. An orchestrator
holds it from Start to RUN END; a Stop of a manager or a keeper finds no hold
and writes nothing. Two ways to resume: type "resume" in the stopped session,
or start a new `/orchestrator` session. Un-pausing the heartbeat is not one:
the keeper reads the record first. Rules: `orchestrator-reference.md` § Fleet
stop; `keeper.md` step 2. The hook's entry sits in `.claude/settings.json`, a
core path a human merges: a repository without it records no Stop, and the
keeper restarts the fleet. Two orchestrators at once: the hold is the last
taker's, so a Stop of the other counts from its next pass on. An `Interrupt` whose sender is unnamed also reads
`user`, so a program that interrupts an orchestrator that way stops the fleet;
the FROZEN fence takes the hold first for that reason.

**What the successor gets.** The successor's prompt is the wake the retiring
session would have armed: the text that session would have run itself, minus
leads and directive-shaped ledger keys, so the swap trusts nothing new. A doorbell's text is never read, so a session that
messages the keeper can make it check sooner, never write a prompt.

**Lineage, bounded.** A `create_session` child sits one level below its
parent; a session reads its `lineage` (`depth`, `limit`) only from
`get_session` with no `session_id`. At `depth == limit`, `create_session`,
`send_later` and every trigger call refuse ("No user or organization setting
changes this limit"). An orchestrator the keeper
starts sits at the keeper's depth plus one; each self-swap sits one level
below its predecessor. So the self-swap runs only while `depth + 1 < limit`;
past it the keeper starts the successor, at the keeper's depth plus one, so
the chain re-roots with nobody's help (`orchestrator-reference.md` § REROOT;
#867). The keeper's spawn may be refused (#866): the old orchestrator arms a
fallback wake before it steps down, and takes its title back when none is LIVE
at that wake and the heartbeat is not paused, so a refusal, or a successor
that dies in its first turn, costs one pass interval, never the fleet. One try a
session; after it, or with no healthy heartbeat, the orchestrator keeps arming
in place and reports `retire waits: lineage`: a human's stop, then a fresh
`/orchestrator`, re-roots it.
"## 0. Start" stops one at the cap with the reason in its push. Managers sit one level below their orchestrator; only
`orchestrator.md` and `keeper.md` call `create_session` or `send_later`
(`grep -ln 'send_later\|create_session' .claude/commands/*.md`). Managers:
[`agent-selection.md`](agent-selection.md), Cost levers, "Fresh session".

## Heartbeat: making the fleet long

Role titles open with one emoji per role (glossary, role title); the
platform adds the Routine's `⚡`.

Dispatch makes the fleet WIDE; the heartbeat makes it LONG. Each session
claims, merges, ends, and the fleet survives only while something fires
the next. Periodic roles add no scheduler and no Routine: their `DUE` lines
ride `dispatch`, which the orchestrator the keeper starts reads.

The heartbeat is a Routine bound to one keeper session per repo
(`.claude/commands/keeper.md`); its prompt `/keeper` names the role and the
title guards it (Prompt, below). The keeper rules live outside
`orchestrator.md`, so an orchestrator never holds the keeper check, which
would start another orchestrator. Each hourly wake, the keeper looks for a
pending `/orchestrator pass` wake bound to an `🎼 orchestrator: <owner/repo>`
(glossary, role title) session, or a `RUNNING` or `PENDING` orchestrator it started itself or
that started it, never a FROZEN one (`orchestrator-reference.md` "## 0.
Start" step 3); none = it starts a fresh orchestrator with `create_session`. A live one
whose wake carries `retire=yes` is left alone: it swaps itself (above). A replace re-roots the
keeper at the replacing session's depth plus one, which is why REGISTER
checks `depth + 2 < limit` before it deletes anything.

**The keeper also reads the update workflow.** A consumer's harness drifts
unnoticed when `update.yml` cannot run (issue 885). So each hourly or
doorbell wake reads its newest completed run on `main` and pushes once per outage on a failed one, and once when two
wakes in a row could not read it (`keeper.md` step 1b). A cloud session can
lack `actions_list`, so the same wake then reads it with `gh api`: one GET,
and the one exception to "sessions use the GitHub MCP server". A schedule
GitHub disabled keeps its last run `success`, so a `success` older than 35
days, longer than a monthly cron, pushes once per run id. The failure push
names no
remedy: the workflow also fails on purpose (consumer files AHEAD of
canonical), where a hand sync fails too.

**Registered by `/orchestrator`.** The heartbeat registers itself when an
orchestrator starts and none exists ("## 0. Start" step 5, REGISTER). REGISTER
starts the keeper with `Run /keeper register`: that first turn takes the post and
starts nothing, so it never starts a second orchestrator onto the registering
one's DRAINED queue. The first hourly wake (`/keeper`) runs the check. The
requester's veto is the pause: a Routine with `enabled` false and an empty
`ended_reason` is never re-enabled, edited or replaced, and nor is one made in
the UI. Any `ended_reason` but `auto_disabled_session_gone` counts as a pause,
and a replace takes only a Routine whose prompt is exactly `/keeper` (or the
older spec's `/orchestrator keeper`). A pause stops the hourly restarts, not a
running orchestrator's `send_later` chain; the human's stop does both
(`orchestrator-reference.md`, "Human stop").

**Bound, not fresh.** A Routine `create_trigger` makes from a session with
`create_new_session_on_fire` reads `created_via: meta_mcp`; its fired session
has `sources: []`, no `create_session`, `list_sessions`, `get_session` or
GitHub tools, and the permission check refuses `./joharness.sh` from the
clone it makes (`create_trigger` + `fire_trigger`). `create_trigger` takes no
repository. A keeper made with `create_session` and a `source_url` has the
repository and the tools, so the Routine wakes it instead. "Run now" fires a
fresh session titled `⚡ <Routine name>` with no repository and no
`/orchestrator`, live keeper or not; on a Routine whose keeper is `ARCHIVED` it
also rebinds `persistent_session_id` to it while `last_run` reads
`SUCCEEDED`. So "Run now" never restarts the fleet; a new `/orchestrator`
session does, keeper archived or not: the check reads `keeper-gone` and
REPLACE restores the keeper. The check runs every pass and its `get_session`
on the bound session is never skipped: its `ok` line carries `session_status`
and `updated_at`, which only that read returns.

**Keeper liveness reads wakes, not sessions.** `list_sessions` is too large
to read hourly into one persistent context; a pending wake costs one
`list_triggers` (account-wide, each wake with its `persistent_session_id` and
`derived_state.prompt`) and a `get_session` per candidate. An orchestrator
mid-pass has no pending wake (a self-swap successor's first turn has
its cover wake, above), so the keeper also counts the one it last
started, and its own `parent_session_id`, while that reads `RUNNING` or
`PENDING`: an hourly wake can land inside the parent's first start (the
orchestrator whose REGISTER or replace made the keeper), before it arms a
wake. A human-started orchestrator missed that way makes two; "## 0. Start"
step 3 lets the older proceed and the newer exit. A DRAINED fleet costs one
short orchestrator session an hour.

**The keeper's context: compaction bounds it, re-reading makes it safe.**
The keeper is one session woken hourly, so its context grows until the
platform compacts it, and a compaction keeps a summary, not the rules: a
`create_session` rebuilt from one dropped `source_url` and started an
orchestrator with no checkout. So every wake reads `keeper.md` whole off
`origin/main` before it acts, and every spawn it makes passes the Source
check its orchestrator's spawns pass (`orchestrator-reference.md`, Create
session). It never rotates as the orchestrator does: a successor is a
`create_session` child, one lineage level deeper (two through REPLACE),
and at the measured cap of 8 a few rotations leave its orchestrators unable
to spawn (Lineage stays flat). `list_triggers` filtered to enabled
one-shots keeps each wake's intake small. NOT LIVE starts one whatever
another session's text says; a started one still not up on the next wake
pushes, so a stalled fleet reaches a human within the hour.

The spec every orchestrator checks at start and on every pass after the first
(`orchestrator-reference.md`, "## 0. Start" step 5; a session-made stale one is
replaced, any other `heartbeat stale` or `heartbeat duplicated` line pushes):

- **Name**: `💗 heartbeat: <owner/repo>`, a SET writes the heart, a MATCH accepts the bare `heartbeat: <owner/repo>` too — how the check tells it from
  another repo's heartbeat.
- **Binding**: `persistent_session_id` = a session titled `🔑 keeper:
  <owner/repo>` (glossary, role title), not `ARCHIVED`. An archived keeper disables the Routine
  (`auto_disabled_session_gone`); the next `/orchestrator` replaces both.
- **Cadence**: hourly floor (`*/5 * * * *` is refused). The Routine backs
  the `send_later` chain; it does not replace it.
- **Prompt**: exactly `/keeper`. It invokes the keeper command; the
  keeper's title guards it. A Routine on the older spec's `/orchestrator keeper`
  still counts as up to date: `orchestrator.md` sends a keeper-titled
  session to `keeper.md`, so a rename never costs a replace.
- **Stop**: `update_trigger` `enabled: false` pauses (the veto),
  `delete_trigger` removes and lets the next `/orchestrator` register a new
  one. A Routine not named `💗 heartbeat: <owner/repo>` (or bare) never counts and
  is never touched. Read `last_run`, never `next_run_at` (a paused Routine
  keeps a stale one).
- **The chain can end silently.** A `send_later` link can be delivered and
  never run (`SUCCEEDED`, identical to a healthy link, however long idle), or fail with `auto_disabled_session_gone`. `last_run` reports
  delivery, not execution — which is why the Routine exists.
- **A frozen orchestrator still reading `RUNNING`** makes every started
  orchestrator exit at step 0's one-orchestrator check. Resolved by the
  FROZEN rule (`orchestrator-reference.md` "## 0. Start" step 3): `RUNNING`
  with no event past `JOHARNESS_STALL_MINUTES` (45 minutes at least) and no pending pass wake is
  never LIVE, and the next orchestrator interrupts it and retitles it
  retired.
- **Firing over a live fleet**: nothing special — claimed plans are not free;
  an unpushed claim is invisible.

## Not constrained, by decision

No cap on work per run, no halt on red `main`, no ban on sessions spawning
sessions. A session proposes them with evidence; it never adds one on its
own judgment (money, `.agents/harness/AGENTS.md`, Decide alone). The lever is the Routine pause.

## `dispatch` run from a manager's own branch

`dispatch` reads each branch's claim through the handover hook, which lists
every branch but the checked-out one. Run FROM a manager's branch, that
manager's row reads status `?`, 0 findings and no `CEILING?`; the same head
read from any other branch is in full. The branch name is not the cause: a
`<stem>-<session id>` suffix reads in full (selftest `dispatch.sh`, the `sfx`
case). A consumer once read the blank row as a stem lookup because its
reproduction was checked out on the suffixed branch and its "bare stem"
control was not. The orchestrator never sits on a manager's branch; `review`
reads the own file directly, so it counts there.
