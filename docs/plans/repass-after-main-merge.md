---
plan: repass-after-main-merge
urgency: normal
agent: opus
effort: high
needs: none
requirement: none
serves: all
issue: 1031
scope: shared:joharness.sh, shared:.agents/harness/selftest/review.sh
---

## Goal

An owed verifier re-pass must not disappear because the branch merged a `main`
that changed something under `docs/handover/` (issue 1031).

## Scope

- `joharness.sh:review_repass_owed`, `joharness.sh:fb_workstream` — on a `main`
  base, find the branch's retired workstream file, and the fix commit, after a
  merge of `main`.
- `.agents/harness/selftest/review.sh` — the cases under Acceptance.

## Assumptions

- A1: a `(verifier) ... (fixed)` line in an added then removed workstream file
  owes a re-pass; after `git merge --no-ff main`, where `main` changed a file
  under `docs/handover/`, `review` prints no re-pass line — evidence: scratch
  repo, `JOHARNESS_REVIEW=on ./joharness.sh review` at origin/main f20826b4
  (2026-12-24) — confidence: high
- A2: the cause is history simplification: both walks pass `--full-history`
  only when `not`/`main` is set — evidence: `joharness.sh:fb_workstream`,
  `joharness.sh:review_repass_owed` — confidence: high
- A3: `--full-history ^origin/main` on every base reads records of merged side
  branches: a real debt lost, a false one added, a merge base too old —
  evidence: that patch fails the rmm-clean, rmm-owes and rmm-late cases
  (2026-12-24) — confidence: high
- A4: "the branch's own" = a file its first-parent line added or edited, in the
  version the tip holds or held last, carried through each merge. A branch whose
  line wrote none answers for any record its range wrote. `fb_workstream` changes
  for every caller. — evidence: the rmm- cases, 874 merged edges, none reading
  fewer findings — confidence: high

## Out of scope

- A file or a `## Review` change made only in a merge commit: plan
  `merge-commit-finding-reads`.
- `lint_ws_content`, `fin_own_ws`, `fin_promote` (merge ref and side branch
  reads): not this issue.

## Acceptance

- New selftest case: the A1 shape — output holds `verifier re-pass owed: r7`
  after the merge of `main`. FAILS without the fix.
- The two side-branch cases below: the side record is `aside.md`, the own file
  `own.md` (`fb_workstream` takes the first name in sort order), and `main` is
  merged after. They guard against the A3 patch; the false-debt one is green
  today.
- New selftest case: a side branch the branch merges carries its own workstream
  record with a `(verifier) (fixed)` line and no pass line, while the branch's
  own file has a pass line after its fixes — no re-pass line is added by the
  side record.
- New selftest case: the branch owes a re-pass and a merged side branch's
  record holds a pass line — the debt stays.
- New selftest case: the A1 shape — the printed `merge base` is the parent of
  the commit that first wrote `r7`.
- New selftest case: an unretired side record whose `r7` was merged before the
  branch wrote its own — the debt stays, the printed `merge base` is the parent
  of the branch's own commit. FAILS with a plain `--full-history` `-S` walk.
- In every case that merges `main` unstacked, but where `main` reuses the name
  `own.md` itself, `main` brings a record sorting before `own.md`, with a fixed
  `(verifier)` line; `aside.md` is retired on the side branch unless named
  unretired.
- `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — 0 failed. `joharness.sh` ships to consumers.

## Escape

- Entry, Gate, Route: answer in the pull request body, each with its command.

## Where to look

- `joharness.sh:review_repass_owed`, `joharness.sh:fb_workstream`.
- `joharness.sh:fin_own_ws` — how issue 1027 used `--full-history`.
- `.agents/harness/selftest/review.sh:write_ws` — fixture helper.

## Traps

- A test for a fix must FAIL without it.
- NEVER skip, disable or quarantine a test to get green.
- A stacked base and a merge ref already work (issue 1011): keep their cases green.
