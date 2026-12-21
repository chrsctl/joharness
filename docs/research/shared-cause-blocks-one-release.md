---
research: shared-cause-blocks-one-release
urgency: normal
agent: opus
effort: medium
graduates: .agents/docs/orchestrator-reference.md
---

<!--
Consumer report from chrsctl/gx. Canonical decides; nothing here is a plan.
-->

## Question

Does `dispatch` report N blocked managers that share one reason word and one named external host as one block, and does anything release them together once that cause clears?

## Echo

One external cause (a rejected registry token) blocked several managers at
once. Each reported it separately, and a human then had to wake each one by
hand. Asked here: does the harness see "one cause, N victims" anywhere, in the
verdict or in the release path? If it does not, N blocks cost the human and
the orchestrator N reads and N relays for one fix.

## Sweep

`goal-directed`: complete means every place canonical prints a blocked count
or releases a block, read on canonical's checkout only (HEAD `c5771bd`).

## What would settle it

Settled "yes": a dispatch line, a `RELEASE:` flag or an orchestrator rule
that keys on a shared reason and host. Settled "no": the verdict counts blocks
with no cause key, and every `credentials:` block is excluded from the one
release path that exists.

## Method

On chrsctl/gx (the consumer), measured by the orchestrator session
`session_01J1YMK3YK1m8Np5T54qXNpZ`, 2026-12-10 ~00:20Z:

- `./joharness.sh dispatch`
- `curl -s -o /dev/null -w '%{http_code}' https://npm.pkg.github.com/@chrsctl%2freeve-ui`
- `npm view @chrsctl/reeve-ui version`

On canonical, read only:

- `grep -n "manager(s) blocked" joharness.sh`
- `sed -n 5990,6010p joharness.sh`
- `grep -rniE "same host|npm\.pkg|401|one cause|common cause|shared cause|group(ed|s)? by" .agents/docs/orchestrator-reference.md .agents/docs/orchestrated.md .claude/commands/orchestrator.md .claude/commands/manager.md AGENTS.md`

## Findings

- **One external cause blocked six managers, and dispatch printed them as
  eight unrelated blocks.** `dispatch` on gx listed 8 BLOCKED managers. Six
  had `next: credentials: ...` naming the same host and status:
  npm.pkg.github.com answering 401 to `npm ci` of `@chrsctl/reeve-ui` in
  `platform/web`, which turned finish's local-check (`crm-all.sh`) red. The
  branches: `claude/go-worker-stale-sites`,
  `claude/go-worker-only-workflow-kinds-1796855836`, `claude/go-goldens-cli`,
  `claude/go-goldens-live-protocols`, `claude/go-goldens-live-services`,
  `claude/go-declared-row-raises-bigint`. Each posted its own
  `decision needed: credentials:` question (for example chrsctl/gx PR #2672,
  comment 2026-12-09T23:42:44Z).
- **The cause was one fact, checkable from outside.** In the orchestrator's
  container the `curl` above returned 401 before the human renewed the
  environment's network secret and 200 after; `npm view @chrsctl/reeve-ui
  version` then returned 1.5.0.
- **The release was N manual relays.** After the renewal the orchestrator
  sent each of the six a separate `send_message`. Five then merged: #2673,
  #2666, #2667, #2664, #2678.
- **Canonical's verdict carries no cause key.** The line is
  `printf '            %s manager(s) blocked: report to the human, never respawn\n' ...`
  at `joharness.sh:11945`, a bare count of `n_blocked` less the parked,
  release and own-park counts. No awk or sort keyed on the `next:` reason word
  or a host precedes it.
- **The one release path excludes this reason.** The needs-edge scan at
  `joharness.sh:5999-6001` skips `credentials:*` (with `money:`, `hardware:`,
  `core path:`, `github:`, `respawns:`, `defect:`), and `orchestrated.md`'s
  `RELEASE:` row names the same exclusions. A `credentials:` block is never a
  `RELEASE:` candidate.
- **The relay rule is per branch, and for `credentials:` per human turn.**
  `orchestrator-reference.md` § Relay releases one branch's own
  `decision needed:` answer ("never another question's answer on the same
  item") and says a `credentials:` block takes "the human's own typing in
  YOUR turn or on GitHub". Nothing says one answer covers sibling blocks that
  name the same cause.
- **Canonical does not already carry the rule.** The grep over
  `orchestrator-reference.md`, `orchestrated.md`, `orchestrator.md`,
  `manager.md` and `AGENTS.md` for host, 401 and cause-grouping terms found no
  match about blocks. (`orchestrated.md:397` matched "gx #2401" only.)

Dropped: none. Not measured: how often one cause blocks several managers; gx
shows one incident, six of eight blocks, on one day.

## Consequence for the queue

Canonical decides. What the evidence supports, by file:

- `joharness.sh` (dispatch verdict, near line 11945): print blocks that share
  a reason word and a first host-shaped token in `next:` as one line,
  `<n> managers blocked on <reason> <host>: <branches>`, instead of only the
  count. The verdict word does not change.
- `.agents/docs/orchestrator-reference.md` § Relay: a rule that when the human
  answers one block of a shared cause, the orchestrator checks whether each
  sibling's blocking fact now holds (the `curl` above) before relaying, and
  relays to all. It must stay inside the existing gate: a `credentials:` relay
  still needs the human's typing, never a peer's message.
- `.claude/commands/manager.md` § 3: a blocked manager greps the open
  `decision needed:` questions for its own reason and host and cites the
  existing one instead of posting a sixth.

A reader may also decide the cost is rare enough to leave as is.

## Verification

Second context: a verifier that did not write the answer re-took the canonical
reads on `1863555b`.

- Count line, `credentials:*` excluded from the needs-edge scan: GROUNDED.
- "No awk or sort keyed on the `next:` reason word or a host precedes it":
  REFUTED in part. An `awk` groups `core path: waiting on #<n>` rows by pull
  request just before the count; nothing groups an outside cause.
- The gx readings (dispatch output, `curl`, `npm view`, comments, merges):
  WEAK, outside this checkout.

Answer: no. Graduated into § Relay; the dispatch line is plan
`blocked-reason-line`.

## Graduates to

`.agents/docs/orchestrator-reference.md`, because the release of sibling
blocks is the orchestrator's relay step; the verdict-line change would land in
`joharness.sh` from a plan this answer produces.
