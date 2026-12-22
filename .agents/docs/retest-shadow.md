# Retest shadow

When the base moves after a green `finish`, a path both sides changed forces a
`RETEST` of every suite it feeds
([consumer-repos.md](consumer-repos.md), "The finish loop"). Often the base only
registered another suite. This page measures whether a reader of the actual
change would have been right to skip some. SHADOW: the retest runs as without
it; the reader's answer is recorded and changes nothing.

On: `JOHARNESS_RETEST_SHADOW=1` in the environment, beside
`JOHARNESS_CHECKS=local`, from the certifying run on (that run keeps the suite
names). It needs a `local-check` that reports its units
(`JOHARNESS_LOCAL_CHECK_UNITS`, consumer-repos.md, "Resuming a timed-out run").

## When finish printed `SHADOW`

`SHADOW` names `<git-dir>/joharness-shadow-<sha>-reconcile`. Do this before the
next `finish`: a full run removes every shadow file.

1. Its header says `forced: all RERUN` or `units: none kept`? Stop: nothing to
   judge.
2. Spawn `.claude/agents/retest-reader.md`. Its prompt is that path, nothing
   else. Never tell it how the retest ended.
3. Write its lines, TABs kept, to `<git-dir>/joharness-shadow-<sha>-answers`.
   Never in the checkout: an untracked file reds the next `finish`.
4. `./joharness.sh retest-shadow <sha> <answers file>`, output pasted into the
   pull request body: the one durable record, the workstream file is gone by
   then.

`SHADOW unavailable` = a file could not be written: this run is not measured,
nothing else changed. No step here is a merge condition; skipping it costs a
measurement, never a merge.

## Reading the counts

| Field | Is |
| --- | --- |
| `carry` | certified suites the reader would have skipped |
| `judged` | of those, the ones the retest did run |
| `not-run` | the rest: evidence of nothing, never a right answer |
| `wrong` | judged carries whose suite went red |
| `unreadable` | answer lines that did not parse; a code fence or the bare word `nothing` is skipped, not counted |
| `red-unnamed` | red or timed-out runs that named no red suite |

- `wrong` above 0: check for a flaky suite before believing it.
- `red-unnamed` above 0: `wrong` may be too low; find the suite by hand.
- No answer, two that differ, or one that does not parse = `RERUN`.
- A line `<unit> NONE red`: a suite went red that neither the certificate nor the
  reader named. No carry was wrong; the reader missed an `ADD`.
- A suite the reader carried and the certificate does not name prints nothing:
  only units of the certified set can be carried.

## What it cannot measure

- The reader sees diffs of the retest set only. A clash across disjoint files
  (the base renames a function, the branch adds a call elsewhere) shows in the
  two path lists at most.
- An `ADD` of a suite that did not run is never checked.
- A scoped retest runs only what its paths feed, so most carries of a well
  scoped check are `not-run`.

## If a human ever switches it on

Not approved. Whether, and on what counts, is the human's decision (issue 898),
asked again with `judged`, `not-run` and `wrong` in front of them. Rules any
switch-on keeps:

- `ci`, the retire check, build and compile, and the consumer's quick suites
  re-run whatever the reader says.
- A hand-resolved product-code conflict and a change to the check itself rerun
  everything (`forced`).
- Only units of the computed set can be carried.
- A carried result certifies nothing: the certificate stays where it was.
