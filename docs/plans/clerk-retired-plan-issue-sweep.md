---
plan: clerk-retired-plan-issue-sweep
urgency: normal
agent: sonnet
effort: high
needs: none
requirement: none
serves: all
issue: none
scope: .claude/commands/clerk.md, shared:joharness.sh, .agents/harness/selftest/clerk.sh
---

## Goal

Issues whose fix plan merged stay open for days and keep being cited as "red on main". In chrsctl/gx a human closed five by hand on 2026-12-03 (#2039, #2146, #2047, #2023, #2260), 6 to 12 days after their fixes, then had to reopen #2023 because CRM5020 had gone red again on 2026-12-02. The clerk reads only issues newer than its `last read`. Add a sweep: an open issue whose plan has retired is closed by the clerk only when nothing has cited it red since the retiring merge. Report: #798, F12. Full report: `git show 1162adc8:docs/research/manager-wall-time-off-the-diff.md`.

## Scope

- `.claude/commands/clerk.md` — a sweep step: for each open issue a retired plan named (`docs/plans/RETIRED.md` lines and merged plan deletions), close with a comment naming the merge, UNLESS a comment or a workstream `## Review` line since that merge cites it red; then comment that instead and leave it open.
- `joharness.sh` — `./joharness.sh clerk` lists the candidates (issue, retiring ref) so the session does not derive them by hand. Git only; no GitHub call (harness commands never call the GitHub API).
- `.agents/harness/selftest/clerk.sh` — cases for the listing.

## Assumptions

- A1: the clerk's verdict pass reads only issues newer than `last read` — evidence: `joharness.sh:clerk_last_read` — confidence: medium; the manager quotes how `clerk_walk` uses it
- A2: a plan's `issue:` survives in git history after the plan file is deleted — evidence: `git log --diff-filter=D -p -- docs/plans/` shows the deleted frontmatter — confidence: high

## Out of scope

- Closing an issue on a plan merely existing. Only a retired one counts.
- Closing `human`-tagged issues or ones carrying `human-review`.

## Acceptance

- `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — `0 failed`.
- A new `clerk.sh` case fails on the merge base's `joharness.sh`.
- Consumer side: after the next harness sync into a consumer, that consumer's `./joharness.sh ci` prints `ci: pass`.

## Where to look

- `joharness.sh:clerk_last_read` — why old issues are never re-read.
- `joharness.sh:clerk_walk` — the walk the sweep joins.
- `.claude/commands/clerk.md:DOES NOT HOLD` — the closing verdict and its evidence form.

## Traps

- Harness commands never call the GitHub API: the listing reads git; the session comments and closes through the GitHub MCP server.
