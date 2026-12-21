---
research: ci-passes-committed-conflict-markers
urgency: normal
agent: sonnet
effort: medium
graduates: .agents/docs/graph.md
---

## Question

Does `./joharness.sh ci` pass a commit in which a node's frontmatter carries
committed merge-conflict markers, with graph lint reading one side's
`needs:` as the plan's edge?

## Echo

A merge of the base into a branch can leave `<<<<<<<` / `=======` /
`>>>>>>>` lines in a plan file, for example when a session resolves the
conflicts it saw and then runs `git add -A`. If `ci` passes such a tree,
graph lint states a `needs:` edge as fact. It has not measured that edge: the
file holds two `needs:` lines, and lint picks one without saying so. What
rests on the answer: `dispatch` schedules from these edges, and `finish`
certifies a head on `ci: pass`.

## Sweep

`goal-directed`: one guard (`ci`, graph lint stage), one input shape
(conflict markers inside frontmatter), measured in the consumer that hit it.

## What would settle it

A commit whose only defect is conflict markers inside a plan's frontmatter.
`ci` red on it settles the question as no. `ci: pass` settles it as yes.

## Method

In consumer `chrsctl/gx`, on a worktree of `origin/main` (2026-12-16). The
probe replaced the `needs:` line of `docs/plans/go-python-fixture.md` with
both sides of a conflict and committed it:

```
<<<<<<< HEAD
needs: <the base's list>, <one extra need>
=======
needs: <the base's list>
>>>>>>> origin/main
```

```
./joharness.sh ci
```

The probe ran twice. In probe A the extra need named no file (`pyfix-x`).
In probe B it named an existing plan (`pyfix-web-admin`).

## Findings

- **`ci` passes a commit with conflict markers in a plan's frontmatter.**
  Probe B, head 373bed7df5: `rc=0 33s`, last line `ci: pass`.
  `git grep -nE '^(<<<<<<<|=======|>>>>>>>)' HEAD -- docs/plans` lists
  lines 6, 8 and 10 of the file.
- **Graph lint reads the first `needs:` and skips the marker lines without
  a word.** Probe A, the same shape: `ci: FAIL (1: graph lint)` with
  `DEAD docs/plans/go-python-fixture.md: needs 'pyfix-x' — no such plan or
  requirement`. `pyfix-x` appears only on the HEAD side, so lint took that
  side as the edge. It printed no warning for the marker lines or for the
  second `needs:` key.
- **It happened in real use.** Merge c01216bda0 on the gx branch
  `pyfix-web` committed the markers. `JOHARNESS_CHECKS=local ./joharness.sh
  finish` then printed `ci: pass` on three heads that carried them, each
  followed by a full green `local-check` (3408–3677 s): ae9c539d8f,
  197f70b94e and 2955cac741. `git show <sha>:docs/plans/go-python-fixture.md
  | grep -cE '^(<<<<<<<|=======|>>>>>>>)'` gives `3` on each. The
  markers were found by hand at the next merge and removed in d62820c0e6.
  The consumer tracks this as gx#2903.
- **Canonical carries no such check today.** On canonical c5771bd,
  `grep -rnE "conflict marker|<<<<<<<|merge marker" joharness.sh .agents
  .claude AGENTS.md` prints nothing. No open canonical issue matches
  `conflict|marker`.

## Consequence for the queue

A proposal; canonical decides. `.agents/docs/graph.md` § Rules gains a red
rule that a node file with a conflict marker at line start is not a node.
Graph lint enforces it, or a `ci` stage over every tracked text file:
`git grep -nE '^(<<<<<<< |=======$|>>>>>>> )'`, where the `=======` form
needs care in Markdown setext headings. A frontmatter reader that meets a
duplicate key refuses it instead of keeping the first.

## Verification

Not yet verified from a second context. The consumer's reporter produced
every finding. The commands and outputs above are quoted from its session
(UNGROUNDED until canonical re-runs probe B).

## Graduates to

`.agents/docs/graph.md`. Graph lint and its rules own what counts as a
readable node, and markers make the `needs:` edge ambiguous.
