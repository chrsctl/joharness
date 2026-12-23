---
plan: direct-build-says-so
urgency: normal
agent: sonnet
effort: medium
needs: none
requirement: none
issue: 948
scope: shared:.agents/docs/handover.md, shared:.agents/docs/handover/TEMPLATE.md, shared:.agents/docs/plans.md, shared:.agents/docs/manager-reference.md, shared:.claude/commands/manager.md, shared:.agents/harness/selftest/orchestrated.sh, shared:.agents/harness/selftest/reading-budget.sh
---

## Goal

Issue 948: a person reading the issue list must be able to tell "being
built", "fixed without a clerk" and "missed" apart, and the clerk must not
plan an issue a running plan build is already settling. A few rule lines; no
new role, service or command.

## Scope

- `.agents/docs/handover.md` § Claiming an issue — for every session, whatever
  its role:
  - Claim pushed, and no footed `clerk:` comment on issue N (an unfooted one is
    data, not a verdict), and no comment already names this branch: post ONE comment (`add_issue_comment`), first line
    `Building this directly on branch <branch>, no clerk pass.`, ending with
    the attribution footer the session's system prompt names.
  - That comment never opens a line with `clerk:`, `scout:`, `decision
    needed:`, `answered:` or `not done:`; other readers act on those.
  - Not for an issue titled `question:` (a manager's question, not a build).
  - At pull request open, a body naming `Closes #N` or `Refs #N`:
    `manager-reference.md` § Link the issue, manager or not.
  - A comment call that fails, or no GitHub MCP: name it in the final report
    line; never block or retry.
- `.agents/docs/handover/TEMPLATE.md` — in the `issue` paragraph, one
  sentence: the claim may owe the issue a comment (same section).
- `.agents/docs/plans.md`:
  - § Fast lane — one sentence: a fast-lane branch naming `issue:` owes both
    comments (`handover.md`, Claiming an issue). These sessions read no
    manager file.
  - Shape, the `issue` bullet — "name it before the retire commit" becomes:
    name it as soon as the build shows it, and push.
- `.agents/docs/manager-reference.md`:
  - § Link the issue — heading stays; opens "every session whose pull request
    body names one and that built for it, manager or not"; skip an issue where a
    comment already names this pull request. A clerk or retro plan-only pull
    request never runs it: a clerk's body lists every issue read as `Refs #N`,
    and its verdict comment is the one comment (`clerk.md` §3).
  - § Plan issue — an issue the work settles whole that the plan does not
    name, and that `./joharness.sh clerk` does not list under `planned`: add it
    to the plan's `issue:` (`issue: none` = replace), commit, push, as soon as
    the build shows it. `planned` = another plan's: not added, body `Refs #M`.
    `claimed` does not count: it lists this branch's own claim and those
    of sessions that died without releasing. Settled only in part = `Refs #M`, not added.
- `.claude/commands/manager.md` §4 — `Plan names issue: N?` does not fire for
  `issue: none`, and is read late. One line at §2, next to the commit rule:
  the work settles an issue the plan does not name = ref § Plan issue, at once.
- `.agents/harness/selftest/orchestrated.sh` — needles, under Acceptance.
- `.agents/harness/selftest/reading-budget.sh` — only if `manager.md` cannot be
  trimmed to its bound; say why in the bound's comment.

## Assumptions

- A1: a footed comment neither reopens nor hides a clerk verdict, answers no
  question, and cites nothing for the sweep — evidence:
  `.claude/commands/clerk.md:minus footed comments`,
  `.agents/docs/orchestrated.md:A footed comment answers`,
  `.agents/docs/clerk-sweep.md:A footed comment is` — confidence: high
- A2: a workstream `issue:` holds one number; a list is red in `ci` and the
  clerk drops all of it — evidence: `joharness.sh:issue_verdict`,
  `joharness.sh:clerk_issue_nums` — confidence: high
- A3: a plan's `issue:` edited on an unmerged, pushed branch lists under
  `planned` — evidence: `joharness.sh:clerk_issue_nums` reads `docs/plans` on
  every unmerged `refs/remotes/origin` branch — confidence: high
- A4: nothing has a direct or fast-lane session comment on an issue today —
  evidence: `grep -rn 'Link the issue' .claude .agents/docs` names
  `manager.md` and `manager-reference.md` only — confidence: high

## Out of scope

- A list in a workstream file's `issue:` (the issue's point 3 as worded). The
  hook, the lint and the fast-retire reader all take one number; the plan's
  `issue:` already takes a list and gets the same result, listed `planned`.
- Covering the window between the retire commit and the merge, where the added
  number is on no tree: the pull request's `Closes #M` ends it at merge.
- A `finish` reminder. Harness commands call no GitHub API, so `finish` cannot
  see whether the comment exists.
- Removing or editing the first comment when a build is abandoned. It names the
  branch; the claim in git keeps the issue `claimed` until its file says `status:
  abandoned`, as today.
- `.claude/commands/clerk.md`: no change needed (A1; the § Link the issue
  exemption lives in the reference).
- `.agents/docs/plans/TEMPLATE.md` and `orchestrated.md`'s "before the retire
  commit": both stay true, as the latest point the number may arrive.
- Comments on issues already closed without one.

## Acceptance

- New needles in `orchestrated.sh`, each FAIL with the five rule files put back
  to `origin/main` and pass after: the first line `no clerk pass` in
  `handover.md`; the pointer in `handover/TEMPLATE.md`; the § Fast lane pointer
  and the Shape `issue` bullet in `plans.md`; `manager or not` and the clerk
  exemption in `manager-reference.md`; § Plan issue's "settles whole" rule; the
  `manager.md` §2 pointer.
- `grep -c 'no clerk pass' .agents/docs/handover.md` — 1 or more (0 before).
- `git diff origin/main...HEAD -- joharness.sh` — empty.
- `./joharness.sh ci` — `ci: pass`; `./joharness.sh verify` — 0 failed.
- Consumer check (SHIPS): in a consumer synced to the merged head,
  `grep -c 'no clerk pass' .agents/docs/handover.md` — 1 or more, and
  `./joharness.sh ci` — `ci: pass`.

## Where to look

- `.agents/docs/handover.md:## Claiming an issue`
- `.agents/docs/manager-reference.md:## Plan issue`
- `.agents/docs/manager-reference.md:## Link the issue`
- `.agents/docs/plans.md:## Fast lane`
- `.agents/harness/selftest/orchestrated.sh:mgrreftext` — the needle helpers.

## Traps

- Byte bounds (`.agents/harness/selftest/reading-budget.sh:rb_bound`), `wc -c`
  on 2026-12-22 at 2e028155: `manager.md` 10274 of 10279. Trim first.
- `orchestrated.sh` pins "Link the issue" in `manager.md`; keep that line.
- `blocked-question-has-an-item` edits `manager.md`, `manager-reference.md`,
  `orchestrated.sh` and `reading-budget.sh` too, and has a manager write
  `issue:` for a `question:` issue: keep the `question:` exception above.
- Other open plans also edit `orchestrated.sh` and `reading-budget.sh`; keep
  the needles in one block.
