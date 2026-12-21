---
plan: upstream-report-files-issue
urgency: normal
agent: sonnet
effort: high
needs: none
requirement: none
issue: 900
scope: .claude/commands/upstream-report.md, .agents/docs/feedback.md, shared:.agents/docs/manager-reference.md, .agents/docs/leftover.md, shared:joharness.sh, .agents/harness/selftest/upstream.sh, shared:.agents/harness/selftest/reading-budget.sh
---

## Goal

A consumer's report filed as a pull request has no reader (issue 900): the
reporter must exit without merging, `dispatch` cannot schedule an unmerged
research node, and the clerk reads issues, not pull requests. File the report
as ONE issue on the canonical, which the clerk already reads.

## Scope

- `.claude/commands/upstream-report.md`
  - § 2: ONE issue on the canonical, title `Report from <repo>: <the
    question>`, never starting `scout:` and with no label. Body: `## Question`
    (one answerable sentence), `## Findings` (each with its measurement),
    `## Consequence` (which harness file changes, or none), then the edge, the
    count dropped and why, and the sentence that canonical decides. Nothing
    private. Search canonical's open issues first: same finding = link it, file
    nothing. Then exit. No branch, no file, no pull request.
  - The frontmatter `description`, the opening, § 0 step 3, § 3 step 4 and
    `## Never` say issue where they say pull request or research node.
  - Canonical outside this session's GitHub scope and not addable = hand the
    human the issue text.
- `.agents/docs/feedback.md` § 5 — the same: one issue.
- `.agents/docs/leftover.md` and `.agents/docs/manager-reference.md` — each
  place that lists upstream-report among pull request openers: take it off
  that list where the sentence is about its own pull request.
- `joharness.sh` — `upstream`'s closing text `as ONE research node` says `as
  ONE issue`; any other line there naming its pull request.
- `.agents/harness/selftest/upstream.sh` — the needle follows; add one that
  the command file says to file an issue and opens no pull request.

## Assumptions

- A1: the clerk reads open issues and skips pull requests — evidence:
  `.claude/commands/clerk.md:a pull request (the issues API lists them too)` —
  confidence: high
- A2: a reporter's issue passes the clerk's author gate only when the posting
  identity has write access on the canonical — evidence:
  `.claude/commands/clerk.md:AUTHOR GATE` — confidence: high (else the clerk
  asks a maintainer to re-file; say so in § 2)
- A3: the four reports the issue lists (#889, #890, #891, #893) are merged and
  #873 and #885 have clerk verdicts, so its "Meanwhile" pass is done —
  evidence: `gh api repos/chrsctl/joharness/pulls/893 --jq .merged` printed
  `true` on 2026-12-21, likewise 889, 890, 891 — confidence: high

## Out of scope

- A clerk that merges or closes `Report from` pull requests: the issue's other
  option, a wider merge authority.
- `clerk.md`: its UPSTREAM route already files issues; a report issue is an
  ordinary issue to it.
- Research nodes already on the base, and the issue's "Meanwhile" pass (A3).

## Acceptance

- `grep -c 'docs/research/' .claude/commands/upstream-report.md` — `0` (2
  today: `grep` it first).
- `./joharness.sh ci` — `ci: pass`; `./joharness.sh verify` — 0 failed.
- The changed needle and the new one fail on the unchanged files and pass
  after.
- Consumer check (SHIPS): in a consumer synced to the merged head,
  `./joharness.sh ci` — `ci: pass`, and `./joharness.sh upstream` on a merged
  edge with a placed finding names the issue, not a research node.

## Where to look

- `.claude/commands/upstream-report.md:## 2. One pull request` — the step.
- `.agents/docs/feedback.md:### 5. The manual report` — its summary.
- `joharness.sh:as ONE research node` — the command's pointer.
- `.agents/harness/selftest/upstream.sh:File it by hand` — the needles.

## Traps

- `upstream-report.md` is byte-bound (5250 of 6238 on 2026-12-21,
  `reading-budget.sh`).
- `block-recheck`, `blocked-question-has-an-item`, `answered-block-wakes`,
  `manager-search-before-block` also edit `manager-reference.md`;
  `dispatch-next-keeps-hash`, `retest-reader-shadow` and those first three
  edit `joharness.sh`: merge the base before finish.
