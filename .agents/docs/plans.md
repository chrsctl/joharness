# Plan queue

Pre-scoped work agents execute without human in loop. One file per plan,
under `docs/plans/`, on `main` (same-session plan: on its work branch —
Lifecycle). Queue order (`./joharness.sh dispatch` prints it, reading git
only): unplanned requirements
([`docs/product/`](product.md) — decompose before executing),
then oldest actionable plan here. Issues are not in the queue: the clerk
turns them into plans (`.agents/docs/orchestrated.md`). Nothing builds
unplanned: an issue or direct ask decomposes into a plan before code — the
plan is where a model gets matched to the work. Exceptions: copy and sync
tasks get no plan (`.agents/docs/handover.md`, "When NOT to write
one"), and the fast lane below.

Written for literal readers ([`agent-selection.md`](agent-selection.md)):
scope AND out-of-scope explicit; agent does what plan says, nothing else.

## Shape

Copy [`TEMPLATE.md`](plans/TEMPLATE.md). Sections:

- **Goal** — why, one paragraph, requester's terms.
- **Scope** — files to create or touch, named.
- **Assumptions** — one bullet each: `A<n>: <claim> — evidence: <path:symbol
  or command> — confidence: high|medium|low`; none = one line saying so. A plan
  added on a branch without the heading reds `ci`. The manager confirms or
  refutes each before the build, into `## Decisions`. Refuted as ABSENT
  ("nothing holds X"): the evidence is the command that would find X, run on
  the branch's base, quoted with its empty output; a comment or doc saying X
  is missing is not evidence. A block resting on it quotes that command.
- **Out of scope** — what a helpful agent would wrongly add. Named so it
  never happens.
- **Acceptance** — commands with expected output. All pass or not done.
- **`## Escape`** — optional; required in a plan the clerk makes from a
  `defect:` issue. Answered in the pull request body, each with its command:
  1. **Entry** — which merge introduced it? Bisect, or say why not.
  2. **Gate** — which check should have caught it, and why did it pass?
  3. **Route** — a gate this repo owns is fixed in this PR or a plan it adds;
     a gate canonical owns gets a `## Review` finding (`rN: <canonical path>
     … (wontfix: canonical's file)`) so `./joharness.sh upstream` reports it.
- **Where to look** — `path:symbol` anchors into existing code. Symbol,
  never line number: `lint_anchors` splits an anchor at the first `:`,
  checks the path and the symbol (`grep -F` in the file), and warns on a
  line number.
- **Traps** — Part 2 prohibitions that bite this plan, restated one line
  each.

Frontmatter: `plan`, `urgency` (`normal` | `urgent`), `agent` (`haiku` |
`sonnet` | `opus` | `fable` — tier that implements), `effort`, optional:

- `needs` — plan names this one reads results of.
- `requirement` — the one this plan serves ([`docs/product/`](product.md)).
- `serves` — which of that requirement's clauses: `<n>[, <n>]` (top-level
  items of its `## Satisfied when`, numbered by position) or `all`. Absent =
  `all`, today's meaning; `serves:` with no number is red, never `all`.
  Integers within the clause count or `all` alone, else `ci` reds. Union over
  a requirement's plans, open and retired, missing a clause = PARTLY PLANNED, offered for
  planning; a branch deleting the requirement while the plans that named it,
  open or retired, leave a clause unserved is red
  ([`product.md`](product.md), Clauses).
- `issue` — the GitHub issue a clerk turned into this plan (`#N`, `N` or
  `none`); `./joharness.sh clerk` lists it PLANNED. One defect filed twice
  = one plan naming both, bare numbers comma-separated (`issue: 1449,
  1450`; a ` #` after the first reads as a comment and `ci` reds the
  dangling comma). Every number counts: PLANNED, a parked manager's RESUME,
  the fix row a DEFECT-BOUND hold spares (`orchestrated.md`, The one stop). The pull request
  closing an issue the plan does not name resumes no park on it: name it as
  soon as the build shows it, and push (`manager-reference.md` § Plan issue).
- `scope` — path prefixes the plan will touch; `none` joins no wave. The queue hook proves
  parallel safety inside a wave of disjoint scopes and names the conflict
  across waves; `needs` alone cannot say two plans edit one file.

Selection rules: [`agent-selection.md`](agent-selection.md). Implementing
session may escalate tier or effort, never downgrade.

## Dependencies and parallel work

Queue = DAG (edge model: [`graph.md`](graph.md)). `needs: other-plan`
blocks a plan while `docs/plans/other-plan.md` exists — file existence IS the
edge. Hook lists blocked plans last with `blocked by:`; never suggests them.
`needs: <requirement>`, for one no plan builds yet, blocks while
`docs/product/<requirement>.md` exists. A gate in prose ("absent at build
time = block") is no edge: `dispatch` cannot read it and spawns the plan
into the block. Once a plan builds what this one reads, name that plan;
`ci` warns while the requirement edge stands beside a plan serving it.

Write `needs` only when this plan reads the other's RESULT; "feels related"
= fake edge. Unblocked plans are independent by construction: run them in
parallel sessions. Work where each step needs the full picture stays ONE
plan, one session — splitting sequential work between agents measured worse
than not splitting (codejunkie99/graph-engineering task-graph rules).

`scope` is only as true as it is complete: write the file the plan REGISTERS
itself in (CI workflow, index, runner list) into `scope`, not only the files
it creates. Undeclared, the hook asserts a parallel wave that is not one.

Mark a path every plan touches `shared:` inside `scope`:

```yaml
scope: src/parser.py, shared:tests/test_all.py
```

`shared:` = "a reconcile merge is expected here": the path stops splitting
waves and the hook names it on the wave line. Mark only a path where a
reconcile is routine. An unmarked overlap still splits, naming the plan it
collided with. A registry left unmarked stalls the fleet: an `OVERLAP-BOUND`
verdict spawns a surveyor that marks registries `shared:` and narrows
bare-directory claims (`.agents/docs/orchestrated.md`, Concurrency). Name the
specific file and mark a true registry `shared:` to spare that pass.

A core path in `scope:` (`./joharness.sh protocol-paths`: the conf, the
settings, `.github`) — `shared:` or not — marks the plan `CORE ONLY` and ranks
it after every other free plan. The agent builds it, a human merges it: its
manager puts the core edit in a `human/<stem>` pull request
(`.agents/docs/manager-reference.md` § Human remainder). Protocol text is not a
core path. Declare core paths anyway: the Stop guard blocks on the diff.

### Numbered artefacts

A plan that will add a numbered artefact (a decision record, a criterion id)
reserves the number in the repository's registry (whatever file the
repository names for it) in the plan's own pull request, and names the number
in `## Scope`. The building branch uses only that number, never renames the
file, and does not list the registry in `scope:` (the reservation already
landed). No registry = no step. A plan carried on its building branch
reserves nothing: that branch claims in-branch. A building branch whose plan
merged ahead of it adds no registry line.

A reservation counts once merged, not while its pull request is open. A plan
pull request picks "next free" from its own base, as does a branch claiming
in-branch (a carried plan, no plan, `plan: fast`, or a rule-breaker); two
picks from two bases land on one number. So EVERY branch holding an unmerged
registry line re-reads the registry after each merge of `origin/main` at
finish (`consumer-repos.md`, "The finish loop") and re-picks when the base
now holds its number, everywhere it named it (registry, `## Scope`, its
files). The later merger loses, whichever kind it is. What catches the
collision is the repository's own registry check in its `local-check`
(overlap and duplicate owner = red), never the merge: lines appended at one
spot conflict, lines inserted at two spots merge clean and hold the number
twice. Registry without such a check = a collision lands unseen.

Why: two branches adding the next number race, and the loser renames
(`.agents/docs/consumer-repos.md`, "A renumber that renames a file").
Reserving in the plan pull request moves the race earlier and, when the
plan pull request loses, to a plan-only file, where losing costs a renumber
of one plan line instead of a renamed file; it does not remove the race.
Measured on chrsctl/gx: clerk PR #1678 reserved CRM7960-7969 in its plan
pull request (`2f6778a61`) and lost the block 7h23m later, at its catch-up
merge `badaa2e0d`, to building branch `reeve-fit-timeline`, which claimed it
in-branch although its plan had merged (`14d9f4d2c`, merged #1686);
renumbered in `402e4b972` (GROUNDED: `git log -1 --format=%ad` and `git show
--cc` on those commits, re-taken by a second session in a clone of
chrsctl/gx). Same shape between two in-branch claims in `d546901d1` (WEAK:
its commit message only). Two rule-following branches off one base race the
same way (GROUNDED, fixture: in a fresh repo commit `blocks.md` holding
`- X10-19: a`; branches A and B each append `- X20-29: <name>`; merge A into
main, then main into B: exit 1, `blocks.md` conflicted. Branch C instead
inserts its `X20-29` line after line 1: merge exit 0, block held twice).
A harness-side check was weighed and not built: the harness names no
registry format, so only the repository can parse its own.

### A human remainder

A core-path edit never lands on a session's branch: it lives in a pull
request on branch `human/<stem>`, labelled `human-review`, opened by the manager before the
retire commit: the core-path edit alone, `ci` run on it. Only a human merges
it. Procedure: `.claude/commands/manager.md` §2; bounds:
`.agents/docs/orchestrated.md`.

`./joharness.sh curate` reports a plan whose `scope:` no longer covers its
`## Scope`, claims a whole directory, or shares an unmarked registry;
`curate --apply` repairs these on plans the branch adds, never another's
(`[author]` in the report), and `ci` fails a branch whose own added plans
still need one. In `## Scope` write full paths: a bare file name is added only when it is
at the root, or marked new and no deeper file is called that. `./joharness.sh curate` also prints the proposals (decompose, order) for the plan author.

## Does this plan reach consumers

`ci`'s ship-scope stage reads a plan's `scope:` and says whether the work
lands in every consumer at its next sync, matching each path against the sync
engine's lists (`.agents/scripts/sync-to-consumer.sh`). Derived, not declared.
SHIPS changes what Acceptance owes: name a check a consumer runs. The stage
reports and never reds. Whole queue: `JOHARNESS_SHIP=all`.

## What identifies a plan

The filename, and nothing else: `queue-context.sh:stem` strips directory and
`.md` (`joharness.sh:lint_stem` is the lint's copy). Two plan files are two
items at every scheduling reader, even for ONE defect. Readers that compare
plans: `scope:` overlap (`wave_split_hit`: a HOLD, not a retirement;
declared paths only), `curate` DECLUTTER (no `scope:` path exists any more),
`issue:` (`./joharness.sh clerk` skips an issue a plan already names),
`dispatch_branch_plans` (`.agents/docs/orchestrated.md`, "A plan the queue
cannot see": visibility, not pairing). No deduping key exists beyond the
filename.

- **Before filing a plan for a failure, search for one.** `git grep` the
  failing step or test name across `docs/plans/` on fresh `origin/main` AND
  on every unmerged branch (`git for-each-ref refs/remotes/origin`), and read
  `./joharness.sh dispatch`'s `plans on a branch` block. Found = no second
  plan (found only on an abandoned branch, `clerk-sweep.md`, is not found); a lead or a note instead.
- **A spawn prompt telling a manager to plan the NEXT failure it sees** is
  the case this exists for; its caller owns the search. The channel is a
  `lead` line, relayed and never acted on.

## Lifecycle

- **Claim** = normal Loop claim: workstream file under `docs/handover/` names
  the plan in `plan:`, push. Queue marks the plan `claimed on <branch>` and
  stops suggesting it. The plan file is never edited to claim: no status
  field (`graph.md`, Edges).
- **Done** = the implementing PR deletes the plan file, same PR as code. PR =
  edge to main: in-depth review first (Loop step 5).
  The deleting commit carries a trailer `Outcome: shipped` or `Outcome: no-op`;
  `ci` stage `retire outcome` checks it against the diff, curate's and the
  clerk's deletions included.
  `Outcome:` goes in the SAME final paragraph as `Co-Authored-By` /
  `Claude-Session`, no blank line between; elsewhere it reads as no trailer.
  Run `./joharness.sh ci` after the retire commit, before the push. Pushed
  without it, or with a wrong one: a later EMPTY commit carries the trailer
  (`git commit --allow-empty`, the command `ci` prints), and the newest such
  commit is the record, over the delete's own, for every earlier delete. A
  work commit's trailer never stands in, nor a commit a merge brought (a
  worker's or the base's): the branch's own line only.
  Never a new branch for it (chrsctl/gx, 2026-12-07: three managers re-cut
  theirs).
- **Same-session plan** = plan for an issue or direct ask the writing session
  executes itself. Lives on the work branch, never `main`; deleted in the
  same PR as the code. Handed off instead = a PR adding only the plan.
- **Spawning in parallel** = the CALLER names each session's plan in its
  prompt: a claim exists only after the first push, so two sessions started
  against one queue can both pick the top plan.
- **Intake**: an issue, a requirement, or a plan through a pull request; no
  session writes a plan from a detector. A session at the edge prints DRAINED
  and exits (`.agents/docs/orchestrated.md`, Heartbeat).
- **Stale plan** (code moved under it): fix in place on `main` via small PR,
  or delete if obsolete. Every claim in a plan = hypothesis until checked
  against code.

## Fast lane

`plan: fast` in a workstream file = no plan file, for a typo-sized fix where a
plan, its claim and its retire cost more than the change. Workstream file,
review, verifier, `ci`, `verify`, `finish` all stay. A fast-lane branch naming
`issue:` owes both issue comments (`handover.md`, Claiming an issue).

`ci` stage `fast lane` reds each breach by name. A branch declares the lane
with a `docs/handover/` file saying `plan: fast` that it changed, or added and
retired; one inherited untouched from `main` binds nobody (an edit that leaves
it saying `fast` claims the lane). A symlink never claims. Against the merge
base with `origin/main`, working tree and untracked files included:

- exactly one such file;
- at most 3 other paths changed (deleted and renamed paths count; other
  `docs/handover/` files count);
- none at or under a core path (`./joharness.sh protocol-paths`);
- no plan added — the lane builds, it never queues.

Review depth = haiku recipe, whatever `agent:` says, plus the verifier at
haiku (`./joharness.sh review`). `fast` is never an item stem: graph lint reds
`docs/plans/fast.md` and a research or requirement of that name (a consumer
carrying one renames it at sync). Dispatch
never spawns fast-lane work. Bound is 3 because a bigger change is one a plan
pays for: raise it never to fit a case at hand.
