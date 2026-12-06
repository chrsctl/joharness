---
plan: verifier-repass-owed
urgency: normal
agent: sonnet
effort: high
needs: none
requirement: none
serves: all
issue: 874
scope: shared:joharness.sh, .agents/harness/selftest/review.sh, .agents/docs/agent-selection.md, .claude/commands/manager.md
---

## Goal

A `(verifier)` finding recorded `fixed` owes one more verifier pass before the PR (`agent-selection.md`). Nothing checks it: PR #869 merged with r12–r16 fixed and no re-pass. Make a pass visible in `## Review`, make `./joharness.sh review` print what is owed, make `finish` surface it, and say it once in `manager.md` §4.

## Scope

- `.agents/docs/agent-selection.md` — name the pass-line shape in the re-pass paragraph: `- rN: (verifier) pass over <base8>..<head8>: <k> findings` (or `clean`); every verifier pass writes one, even with no finding.
- `joharness.sh:cmd_review` — read the workstream file's `## Review`; when a `(verifier) … (fixed` line comes after the last pass line, print `verifier re-pass owed: rA–rB fixed since the pass over <range>; merge base <sha>` (sha = parent of the earliest fix commit since that pass). Reads only the workstream file and git.
- `joharness.sh` finish — with `JOHARNESS_REVIEW=on`, refuse a head that owes a re-pass; with `off`, print the owed line beside the verdict, do not block.
- `.claude/commands/manager.md` §4 — one line: "a `(verifier)` finding fixed = one re-pass over the fix commits (`agent-selection.md`)".
- `.agents/harness/selftest/review.sh` — cases: owed line printed; no line after a pass line; `finish` refuses on, prints on off.

## Assumptions

- A1: `review` and `ci` check only that a `## Review` record exists — evidence: `agent-selection.md` ("checks the RECORD, never the count") — confidence: high
- A2: the re-pass rule sits in `agent-selection.md` — evidence: issue #874 quote; grep `re-pass` there — confidence: medium (re-grep before editing)

## Out of scope

- A finding fixed but never recorded: Loop step 5 already requires the record first.
- Changing review depth or tiers.

## Acceptance

- `./joharness.sh selftest` — 0 failed, new cases included.
- On a scratch workstream file with `- r1: (verifier) x (fixed)` and no later pass line, `./joharness.sh review` prints `verifier re-pass owed: r1`; after adding a pass line it prints none.
- `./joharness.sh ci` — `ci: pass`; this SHIPS (`review`/`finish` run in a consumer after sync).
- `./joharness.sh verify` — 0 failed.

## Escape

- Entry: a manager fixed verifier findings and merged; nothing noticed the owed pass.
- Gate: `review` prints the owed line; `finish` refuses on `JOHARNESS_REVIEW=on`.
- Route: manager step 5 → 7: re-pass, record the pass line, then `finish`.

## Where to look

- `joharness.sh:cmd_review`, and the finish code that reads the review state.
- `.agents/docs/agent-selection.md` — re-pass paragraph, review churn.
- `.claude/commands/manager.md` §4.

## Traps

- `manager.md` is at its size bound (a sibling plan saw 11 bytes spare): add the one line by trimming elsewhere in §4, never raise the bound.
- `joharness.sh`, `orchestrated.sh` selftest and `agent-selection.md` are also touched by plan `orchestrator-retire-wording`; keep edits to separate regions and rebase on conflict.
- Keep the `off` knob meaning: report, never block.
