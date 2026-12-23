# Clerk sweep

The issue walk reads only issues newer than `last read`, so an issue whose
plan retired is never read again and stays open. The sweep closes it.

`./joharness.sh clerk sweep` (git only) lists candidates, one row an issue:
`#<N>`, the newest retiring merge, its date, that plan's stem, and every
retired plan of the issue as `<stem>@<deleting commit>`, comma-separated. A
plan retires by deleting its file on the base branch; the deleted blob carries
`issue:`. No row: an issue a plan on the base branch names, or one an unmerged
branch ADDS to a plan (an inherited number, or a new file whose stem the base
deleted, is a stale copy). An abandoned
branch does not count: a `clerk-<digit>` branch past
`JOHARNESS_CLERK_STALE_HOURS`, or one that added or changed workstream files
and all of them say `status: abandoned`. A lone `?` = something was
unreadable, the listing is not one.

Intersect the listing with the open issues (`list_issues`, every page) before
reading any issue. For each open one, skip `human-review`, the label `human`
and a scout issue. A `defect:` whose body opens `blocking:` is swept like any
other only when both hold, else skip it: every branch its `blocking:` lines
name that still resolves is an ancestor of `origin/main`; no workstream file on any
unmerged remote branch has a `next:` opening `defect: #<N>:` (a second parker
is never added to the body).

Before closing, read the issue's comments for `not done:` lines and, for
EVERY `<stem>@<commit>` in the row, `git show
<commit>^:docs/plans/<stem>.md` for `## Issue remainder`, and the body of the
pull request that retired it. A part with no route of its own (an open issue,
a live plan) = leave the issue open and comment which part. A plan deleted
unbuilt (the deleting commit or its pull request says withdrawn, refused, held,
superseded or `Outcome: no-op`, or ships nothing of it) retired nothing: unless
another plan in the row carried its work, leave the issue open and say so. A
read that fails = leave it. An open pull request that adds a plan naming the
issue = leave the issue open.

- A counting comment dated after the merge, or a `## Review` line of a
  workstream file on an unmerged branch, citing it still red (failing again,
  reproduced, "red on main") = STILL RED: comment `clerk: STILL RED — #<N>
  cited red since <merge>: <the line>`; leave it open. A footed comment is
  no citation.
- Nothing cites it: close it (`issue_write` `update`, `state: closed`,
  `state_reason: completed`), comment `clerk: RETIRED — plan <stem> merged
  in <merge> (<date>); nothing cites it red since`.
- Unreadable: leave it, name it in the report.

A sweep verdict counts against no batch.
