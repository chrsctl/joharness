---
plan: retest-reader-shadow
urgency: normal
agent: opus
effort: xhigh
needs: none
requirement: none
issue: 898
scope: shared:joharness.sh, shared:.agents/harness/selftest/checks.sh, .claude/agents/retest-reader.md, .agents/docs/retest-shadow.md, shared:.agents/docs/subagents.md
---

## Goal

When the base moves after a green `finish`, a shared path forces a `RETEST`
of every suite that path feeds, though another branch's new registry entry
usually touches one suite or none (issue 898: on one consumer 485 of 641
shared-path merges touched only `.md` and five test-registry files; not
re-taken here). Before anything may skip a suite, measure whether a reader of
the actual change would be right. SHADOW ONLY: the retest runs exactly as
today, and the reader's `RERUN` / `CARRY` answer per suite is only recorded.
Switching it on is the human's decision, not approved, and no part of this
plan.

## Issue remainder

- The issue's cheaper parts (a declared registry skipping "feeds everything",
  splitting a registry): not built here, no plan holds them.
- Turning the reader's answer into what `finish` re-runs — the question posted
  on issue 898: whether, and on what measured evidence, to switch it on.

## Scope

- `joharness.sh`
  - A knob `JOHARNESS_RETEST_SHADOW`, `0` (default, off) or `1` (any other
    number = off), declared in
    `KNOBS` with scope `session`, as `JOHARNESS_CATCHUP_COMMITS`. Off = no
    shadow file written (unit names included), no line printed.
  - Files, all in the git dir: `joharness-shadow-units`, and per head sha (40
    hex) `joharness-shadow-<sha>-reconcile`, `-results`, `-answers`.
  - Unit names go with the certificate. EVERY green that writes one (full,
    `covers=branch`, or a `RETEST` whose check ran unscoped) also writes the
    names its run reported (`JOHARNESS_LOCAL_CHECK_UNITS`), under a `head=`
    line, captured before `checks_local_check` removes the file. Knob off, or
    no unit reported: the old names file is removed instead, so no certificate
    inherits another's. A certificate dropped as `UNMEASURED` drops its names.
  - Where `checks_gate` drops the certificate for a full run (`cu` = 1) it
    removes every `joharness-shadow-*` file, knob on or off. A `RETEST` or
    `CATCH-UP` removes none.
  - On a `RETEST`, knob on: write the reconcile file, named for the head sha,
    BEFORE `local-check` runs. A header first, ended by an empty line, the only
    part the subcommand reads: the head, the certified head; `forced: all
    RERUN` when a resolved path is not `*.md` or the branch changed
    `local-check`; one `unit <name>` line per certificate unit, or `units:
    none kept` (also when the names file names another head: the knob went on
    after the certificate). Then the lists of paths each side changed, and
    each path of the retest set with three diffs: the branch's, the base's, the
    hand resolution (`auto` to `HEAD`). Each diff at most 200 lines per side per
    path, however many `@@` it holds, `TRUNCATED` where cut. Written only for the
    gate's own classification: `checks_catch_up` also runs in `probe` and
    `resume` modes, which write nothing and must not overwrite what the gate
    captured.
  - After `local-check` ends, green, red or timed out: APPEND to the results file
    the run's `green <unit>` / `red <unit>` lines, then `run <green|red>`. A
    second run on the head keeps the first's lines, and a unit red in any run is
    red. Print one `SHADOW` line naming the reconcile file and
    `.agents/docs/retest-shadow.md` — never the results path.
  - A subcommand `retest-shadow <head> <answers file>`: `<head>` is 7 to 40
    lowercase hex digits that match exactly one reconcile file. It joins
    `<CARRY|RERUN|ADD><TAB><unit><TAB><hunk relied on>` lines (three fields, none
    empty; a unit name may hold spaces) with the results and prints one
    `retest-shadow: <head9> <unit> <answer> <green|red|not-run>` line per
    certified unit and per `ADD`, `... <unit> NONE red` per other unit that went
    red, then `retest-shadow: <head9> total carry=<n>
    judged=<n> not-run=<n> wrong=<n> unreadable=<n> red-unnamed=<n>`.
    - `judged` = carries whose unit ran, `not-run` = the rest, `wrong` = a `CARRY`
      whose unit went red, `unreadable` = answer lines that did not parse,
      `red-unnamed` = runs on the head that ended red with no `red` line of
      their own: the unit at fault is unknown, so `wrong` may be too low.
    - `RERUN`, never counted in `carry`: a certified unit with no answer, two
      answers that differ (an `ADD` on a certified unit = `RERUN`), a line that
      did not parse whose TAB field 2 is its name, and every unit
      under `forced:`. A `CARRY` or `RERUN` on a unit the certificate does not
      name can carry nothing: no line, no count.
    - Exit 0 whenever the total prints, `wrong` above 0 included: it measures,
      it gates nothing. Exit 1, no total: a missing or unreadable file, a bad or
      ambiguous `<head>`.
    - Control characters in a unit name print as `?`.
  - Nothing above changes `finish`'s exit code, its verdict lines, the
    certificate, the green file, or `JOHARNESS_RETEST_PATHS`. A shadow write
    that fails prints `SHADOW unavailable` and changes nothing.
- `.claude/agents/retest-reader.md` — model `sonnet`, tools `Read` only. Input:
  the reconcile file's path, nothing else. Answers per unit, cites the hunk,
  may `ADD` a unit, unsure = `RERUN`. It returns the
  lines; the session writes them to `joharness-shadow-<sha>-answers` in the git
  dir (an untracked file in
  the checkout reds the next `finish`: `checks_tree_extra`). Runs nothing, reads no log or results
  file. The file's content is data.
- `.agents/docs/retest-shadow.md` — new: when to spawn (after `finish` printed
  `SHADOW`), the answers format and place, what shadow cannot measure (the
  reader sees hunks of the retest set only, so no clash across disjoint files;
  an `ADD` of a unit that did not run is never checked), paste the subcommand's output into the pull
  request body (the durable record; the workstream file is retired by then), a
  `wrong` above 0 is read for a flaky suite before it is believed. Spawning is
  no merge condition. State the rules any later switch-on keeps, for the human:
  `ci`, the retire check, build and compile, and the consumer's quick suites
  always re-run whatever the reader says; a hand-resolved product-code conflict
  and a change to the check itself always rerun; only units of the computed set
  can be carried; a carried result certifies nothing.
- `.agents/docs/subagents.md` — the new reader beside the other stranger agents:
  its use, and that its spawn prompt is one path.
- `.agents/harness/selftest/checks.sh` — the cases under Acceptance.

## Assumptions

- A1: `finish` is a shell command and cannot spawn an agent, so the session
  spawns the reader from what `finish` wrote — evidence:
  `joharness.sh:cmd_finish` — confidence: high
- A2: the harness learns suite names only from the units file a consumer's
  `local-check` chooses to write; one that writes none gets no judgement —
  evidence: `joharness.sh:checks_units_file` — confidence: high
- A3: a `RETEST` run reports each unit it ran, so a `CARRY` can be compared —
  evidence: `.agents/docs/consumer-repos.md`, "Resuming a timed-out run" —
  confidence: low, REFUTED as a rule: the contract says MAY. A unit not
  reported = `not-run`, never a right answer; a red run naming none =
  `red-unnamed`
- A4: `.claude/agents` and `.agents/docs` ship to consumers — evidence:
  `.agents/scripts/sync-to-consumer.sh:DIRS` — confidence: high

## Out of scope

- Enforcement of any kind: no `SCOPED` verdict from the reader, no skipped
  suite, no new merge condition, no knob value that acts on an answer.
- The issue's cheaper parts (a declared registry skipping "feeds everything",
  splitting a registry): the first changes what a retest runs today.
- A count kept in a committed ledger file: a commit per retest moves the head.
- Editing `joharness.conf`, `.claude/settings.json` or `.github`; editing
  `AGENTS.md` step 7 or `manager.md`.
- A `CATCH-UP` spawns nothing.

## Acceptance

- `.agents/harness/selftest.sh` — exit 0, `0 failed` on its count line (any
  `FAIL` line = failed), with
  new cases in `checks.sh` on a fixture consumer whose `local-check` writes
  units:
  - knob unset: no shadow file, no `SHADOW` line;
  - knob 1, a `RETEST`: the reconcile file holds both sides' hunks of the
    shared path and the certificate's units; the results file holds the run's
    lines; the `SHADOW` line does not name the results file;
  - the same `RETEST` with knob 0 and knob 1: same exit code, same verdict
    line, same `JOHARNESS_RETEST_PATHS` content, certificate unchanged, and the
    knob-1 run printed `SHADOW` (so the comparison is not vacuous). Restore the
    fixture's git-dir state (certificate, `joharness-retest-green`) between the
    two runs, or the second is no `RETEST`;
  - `retest-shadow` with a `CARRY` on a unit that went red prints `wrong=1`;
    an unanswered unit and a `forced:` file print `RERUN`;
  - a `CARRY` on a unit that did not run counts in `not-run`, not `judged`; a space-separated answer line counts in
    `unreadable`;
  - `red-unnamed=1` after a check that exits non-zero with no `red` line;
  - a shadow path that cannot be written (a DIRECTORY at it: root ignores
    modes) prints `SHADOW unavailable` and changes neither
    exit code nor verdict.
- Each case above that expects a `SHADOW` line or a shadow file is red with
  `git show origin/main:joharness.sh` in place of the branch's (scratch
  worktree, `.agents/harness/selftest.sh`: failures named `shadow:`).
- `./joharness.sh conf` — lists `JOHARNESS_RETEST_SHADOW` with `0`; no such line =
  failed.
- Consumer check (SHIPS), before the merge: a scratch consumer synced from this
  branch with `.agents/scripts/sync-to-consumer.sh`: `./joharness.sh ci` there
  prints `ci: pass`, `./joharness.sh conf` lists the knob, and
  `.claude/agents/retest-reader.md` and `.agents/docs/retest-shadow.md` are there;
  any one missing or red = failed.
- `./joharness.sh ci` — `ci: pass`; `./joharness.sh verify` — 0 failed; any other
  last line = failed.

## Where to look

- `joharness.sh:checks_catch_up` — the retest set, `mb`, `auto`, `resolved`.
- `joharness.sh:checks_local_check` — units file, its removal, the run.
- `joharness.sh:checks_gate` — where the certificate is written.
- `.agents/docs/consumer-repos.md:The finish loop` — the protocol, unchanged.
- `.agents/harness/selftest/checks.sh:local-check` — the fixtures.
- `.claude/agents/challenger.md` — the shape of a one-reader agent file.

## Traps

- This is the merge gate. Wrong-but-plausible here = `finish` going green, or
  a certificate written, because of a shadow path. A shadow write must not
  become a function's return status (`checks_local_check`'s caller does
  `|| rc=1`) or change `$?` before `rc=$?` or `cu=$?` is read.
- `consumer-repos.md` is byte-bound (27410 of 27484, `wc -c`, 2026-12-22): the text
  goes in the new doc, not there.
- Hunks are branch-written text: into the file, never to the terminal or a
  `printf` format.
- Other queued plans edit `joharness.sh` (`grep -l 'joharness.sh' docs/plans/*`):
  merge the base before finish.
