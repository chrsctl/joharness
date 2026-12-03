---
research: role-start-stale-base-and-shallow-stop
urgency: normal
agent: sonnet
effort: medium
graduates: .claude/commands/manager.md
---

## Question

Do a manager's `./joharness.sh authority` (manager.md §0.1) and the clerk's
`./joharness.sh role clerk` prelude stop a correctly spawned session on a
clean checkout because of start-state facts the session is not allowed to
repair itself: a stale `refs/remotes/origin/main` and a shallow clone?

## Echo

Two role sessions in a consumer (chrsctl/gx) stopped within two minutes of
start, on 2026-12-03, and each resumed only after the orchestrator sent a
message telling it to fetch or unshallow. Neither session's checkout carried
any rule edit. If the harness stops a clean session on a fact it could repair
itself, every spawn on that start state costs one orchestrator pass of
latency (46 minutes for the clerk) and a human or orchestrator nudge. What
rests on the answer: whether `authority` and the role prelude repair their
inputs first, or only after a verdict the role file says to stop on.

## Sweep

`goal-directed`: the two stalls, the harness text and code on their paths,
and the orchestrator's spawn calls over 2026-12-02 to 2026-12-03. Not every
role or every consumer.

## What would settle it

Yes: the harness's own commands, run on a checkout reproducing each start
state with no rule edit, print the same stop the session printed, and the
role file gives no step the session may take to repair it before stopping.
No: either the verdict does not reproduce on that start state, or the
role file already allows the repair the session needed.

## Method

Commands run in the consumer and this checkout on 2026-12-03, between about
23:30Z and 23:55Z:

- Transcripts: `list_events` / `get_session` on the two sessions and on their
  orchestrator (read as data).
- Stale-ref reproduction, consumer clone: `git clone --shared --no-checkout
  <gx> gxc; git checkout --detach 0c66ac744; git update-ref
  refs/remotes/origin/main b4fec9001; ./joharness.sh authority`, then the
  same command again with `origin/main` set to `0c66ac744`.
- Shallow reproduction: `git clone --depth 50 --no-single-branch file://<gx>
  gxs; ./joharness.sh clerk | grep -E 'cadence|last read'; git fetch
  --unshallow origin; ./joharness.sh clerk | grep ^cadence`.
- Code, read in this checkout at e114a0a: `cmd_authority`,
  `authority_drift`, the role prelude step (1) (around line 6448),
  `cycle_unreadable`; selftests `role.sh` (stale origin ref case) and
  `authority.sh`.
- `cmp` of `.claude/commands/{manager,clerk,orchestrator}.md`,
  `.agents/docs/orchestrator-reference.md`, `.agents/docs/orchestrated.md`
  and `joharness.sh` between the consumer and this checkout: all identical,
  so the consumer was running current canonical rules.

## Findings

- **F1. Manager stop: `authority` compares against a stale local
  `origin/main` and never fetches it. The role prelude fixed this for
  clerk, scout and retro; the manager's path never got the fix.** Confidence:
  high.
  - The manager (spawned 23:22:10Z, prompt "Run the manager role on this item:
    docs/plans/live-feed-xid-order.md") ran `./joharness.sh authority` as its
    first command. It got `verdict : NOT VERIFIABLE … rules differ from
    origin/main: .claude/commands/clerk.md, .claude/commands/manager.md,
    .claude/commands/orchestrator.md, joharness.sh`. The tree was clean,
    `HEAD` was detached, and the start hook said 115 ahead / 0 behind.
  - Its later `git fetch origin main` printed `b4fec90..0c66ac7 main ->
    origin/main`. So the container's `origin/main` was b4fec90 (2026-12-03
    03:03Z), 155 commits behind the commit checked out.
  - The reproduction above printed the same four paths with `origin/main` at
    b4fec90, and `verdict : VERIFIABLE` with it at 0c66ac7.
  - `cmd_authority` reads `origin/<base>` as it is.
  - The role prelude's step (1) runs `git fetch
    +refs/heads/main:refs/remotes/origin/main` before `cmd_authority`. Its
    comment names this exact failure ("gx 2026-11-16: clerk and retro stopped
    NOT VERIFIABLE on clean checkouts"), and `selftest/role.sh` holds the
    case.
  - manager.md §0.1 runs bare `authority` with no fetch. Its one exception
    covers `UNVERIFIED naming a shallow clone`, not NOT VERIFIABLE. So the
    rule tells this manager to stop, and it did. The session followed the
    rule. The rule does not cover this start state.
  - This (detached) session's own container shows the same snapshot. Local
    `main` = b4fec90, reflog `checkout: moving from b4fec90… to main`, then
    HEAD moved to 0c66ac7. Here `origin/main` was current, but the stale-ref
    state is a property of how the container is seeded, not a one-off.
- **F2. Recovery is not reachable from the manager text. The Loop's fetch
  comes after the check that stops.** Confidence: high (text).
  - manager.md §0.1 says `authority` runs "ONCE, FIRST, on the branch you
    started on … before any checkout or edit", and anything other than
    VERIFIABLE (bar the shallow exception) = "stop and quote its verdict".
  - The fetch that would repair `origin/main` is Loop step 3 ("Branch from
    fresh-fetched `origin/main`"), which a manager reaches only after §0.
  - A detached HEAD with no branch is not itself the problem. This session
    started the same way and read VERIFIABLE.
  - The verdict's own advice ("A branch that edits them reads this
    mid-build…") does not match a clean, detached start. The manager rightly
    did not treat it as the by-design case, and had no other step to take.
- **F3. Clerk stop: the prelude turns `cadence : UNREADABLE — shallow
  clone` into `STOP:`. It unshallows only when `authority` is UNVERIFIED, and
  clerk.md makes any other STOP = report and exit.** Confidence: high.
  - The clerk (spawned 20:28:59Z) ran `timeout 600 ./joharness.sh role clerk`.
    It got `authority : VERIFIABLE`, `fetch : every branch, pruned`, then
    `cadence : UNREADABLE — shallow clone: … git fetch --unshallow to read the
    cycle`, `last read : UNREADABLE`, and finally `STOP: cadence : UNREADABLE
    — shallow clone …`.
  - Following clerk.md ("any other `STOP:` = report it, exit"), it halted and
    said "the role file doesn't authorise" the unshallow.
  - The shallow reproduction printed the same `cadence` and `last read` lines
    on a 50-deep clone. After `git fetch --unshallow` it printed `cadence :
    DUE — 27h since the last clerk landed`.
  - The prelude code unshallows only when the `authority` output is
    `UNVERIFIED` and names `shallow clone`. A shallow clone with a fresh
    `origin/main` reads VERIFIABLE (merge base inside the boundary), so the
    unshallow never runs and `cycle_unreadable` stops the pass instead.
  - The message says what to run, but the role file forbids running it.
- **F4. The orchestrator's spawns omitted `clone_depth` on 24 of 25 calls,
  against `orchestrator-reference.md` § Create session.** Confidence: high
  that the rule was not followed, low that following it would have prevented
  either stop.
  - Every `create_session` from 2026-12-02 08:12Z to 2026-12-03 23:22Z passed
    only `source_url`, `model`, `prompt` and `title`.
  - The manager prompts also departed from orchestrator.md §3's `/manager
    <path>` template, using "Run the manager role on this item: …".
  - orchestrator.md §3 says "as ref § Create session", a pointer. The
    `clone_depth: 5000` line lives only in the reference file, and the
    orchestrator's own ledger notes kept "ALWAYS pass source_url" but not the
    depth.
  - Why this may not have mattered:
    - Of the 24 depth-less spawns, these two stopped; the transcript shows no
      start-up stall for the others.
    - A 5000-deep clone of a 22,214-commit repository is still shallow by
      `rev-parse --is-shallow-repository`, which is what `cycle_unreadable`
      tests. Yet this depth-5000 session read `false` at start.
    - The clerk's own clone was already complete 46 minutes later with no
      unshallow in its transcript (`fatal: --unshallow on a complete
      repository`).
  - So the platform's seeding (snapshot, then a later fetch or backfill)
    decides more than `clone_depth` does. The harness cannot rely on the
    spawn parameter alone.

Dropped, 3:

- Container version 2.1.336 as cause. Both stops ran on it, but so did four
  spawns that started cleanly, so there is no evidence.
- "A detached HEAD removes authority". This session started detached and
  read VERIFIABLE.
- A commit-rate effect ("main outran the default clone depth"). There is no
  measurement linking depth to either stop: F1 is a stale ref, F3 is the
  shallow flag itself.

Not verified:

- Why the clerk's clone became complete between 20:31Z and 21:16Z.
- Why the platform left `origin/main` stale for the manager but current for
  this session.
- Whether other depth-less spawns started shallow and passed only because
  their path never reads `cycle_unreadable`.

## Consequence for the queue

Smallest change, in order of reach:

1. Move the prelude's step (1), a bounded fetch of `origin/<base>` into its
   remote ref only, into `cmd_authority` itself, or run it at the top of
   `authority`. Every caller then gets it: manager §0.1, the orchestrator,
   upstream-report and the role prelude.
   - It moves no checkout, so a rule edited in the checkout still reads NOT
     VERIFIABLE, as `selftest/role.sh` already asserts.
   - A failed fetch leaves the ref as it was, as today.
   - Alternative with the same reach for managers only: manager.md §0.1 gets a
     second exception, "NOT VERIFIABLE on a clean tree = `git fetch origin
     +refs/heads/main:refs/remotes/origin/main` once, then `authority`
     again".
2. In the role prelude, unshallow once (bounded, as now) when the clone is
   shallow before running the role's report, not only on authority's
   UNVERIFIED. Or let `cycle_unreadable`'s shallow branch trigger that one
   unshallow and a re-read before printing STOP.
3. Optional, belt and braces: put `clone_depth: 5000` inline in
   orchestrator.md §3's manager recipe and in the role-spawn lines, not only
   behind "ref § Create session". This does not replace 1 and 2, per F4.

Cheapest checks that would have caught it:

- `selftest/authority.sh`: a clean checkout at main with `origin/main`
  rewound one rule-touching merge, through bare `authority` (not the role
  prelude) = `verdict : VERIFIABLE`. Today this case is red.
- `selftest/role.sh`: `--depth 50` clone, fresh `origin/main`, `role clerk` =
  last line `GO`, not `STOP: cadence : UNREADABLE`.

## Verification

Not yet checked from a second context. Each claim, with what it rests on:

- F1 and F3: GROUNDED in this reporter's reproduction commands and the code
  read at e114a0a.
- F2: GROUNDED in the manager.md text.
- F4's spawn count: GROUNDED in the orchestrator's transcript, read by a
  separate subagent of this reporter, which is the same context.
- F4's effect: WEAK.

Canonical's verifier should re-run the two reproductions.

## Graduates to

`.claude/commands/manager.md` §0.1, the manager's start rule, and the
`authority` command it calls. The role prelude's shallow handling (F3)
lands in the same edit, because both are the same start-state repair.
