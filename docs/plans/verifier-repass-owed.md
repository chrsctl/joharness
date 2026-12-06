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

- `.agents/docs/agent-selection.md` — name the pass-line shape in the re-pass paragraph: `- rN: (verifier) pass over <base8>..<head8>: <k> findings (no change)` (`(no change)` is the verdict marker `fb_marker` needs, else `ci` stage `finding verdicts` reds the line); every verifier pass writes one, even with no finding. Reword `agent-selection.md` lines on the review record and the `JOHARNESS_REVIEW` knob text in `joharness.sh` to match.
- `joharness.sh:review_report` (called by `cmd_review` and by `ci`) — read the workstream file's `## Review` from the last surviving version in git (`fb_workstream` does this), since the retire commit deletes the file before `finish` runs; when a `(verifier) … (fixed` line comes after the last pass line, print `verifier re-pass owed: rA–rB fixed since the pass over <range>; merge base <sha>` (sha = parent of the earliest fix commit since that pass). Reads only the workstream file and git.
- `joharness.sh` `ci` review gate (`review_report` / `fin_gate`; `cmd_finish` runs `ci` and reads no review state itself) — with `JOHARNESS_REVIEW=on`, red on a head that owes a re-pass; with `off`, print the owed line beside the verdict, do not block. A workstream file with a `(fixed` verifier line and no pass line at all owes a re-pass from the merge base; no migration for older files.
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
- Selftest fixture (temp repo with a commit past `origin/main` and a workstream file): `- r1: (verifier) x (fixed)` and no pass line — `./joharness.sh review` prints `verifier re-pass owed: r1`; after appending `- r2: (verifier) pass over aaaaaaaa..bbbbbbbb: 0 findings (no change)` it prints no `owed` line.
- Same fixture with the workstream file deleted in the last commit: the owed line still prints (history read).
- Same fixture, `JOHARNESS_REVIEW=on ./joharness.sh ci` is red naming the owed pass; `JOHARNESS_REVIEW=off` prints the line and `ci` does not fail on it.
- A pass line `- r2: (verifier) pass over aaaaaaaa..bbbbbbbb: 0 findings (no change)` does not red `ci` stage `finding verdicts`.
- `./joharness.sh ci` — `ci: pass`; this SHIPS (`review`/`finish` run in a consumer after sync).
- `./joharness.sh verify` — 0 failed.

## Escape

- Entry: PR #869 (merged, r12–r16 fixed, no re-pass); bisect not needed, the rule was never checked.
- Gate: should have been `ci`'s review gate; it passed because it checks only that a `## Review` record exists, never the count. Now it reads pass lines.
- Route: manager step 5 → 7: re-pass, record the pass line, then `finish`.

## Where to look

- `joharness.sh:review_report`, `fin_gate`, `fb_workstream`, `fb_marker`, `lint_finding_markers`.
- `.agents/docs/agent-selection.md` — re-pass paragraph, review churn.
- `.claude/commands/manager.md` §4.

## Traps

- `manager.md` is at its size bound (a sibling plan saw 11 bytes spare): add the one line by trimming elsewhere in §4, never raise the bound.
- Plan `orchestrator-retire-wording` also edits `joharness.sh` (a different line, the `JOHARNESS_ORCHESTRATOR_PASSES` conf row); keep regions separate.
- The retire commit deletes the workstream file: read history, never the tree, at `finish`.
- Keep the `off` knob meaning: report, never block.
