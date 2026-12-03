# Clerk sweep

The issue walk reads only issues newer than `last read`, so an issue whose
plan retired is never read again and stays open. The sweep closes it.

`./joharness.sh clerk sweep` (git only) lists candidates, one row each:
`#<N>`, the retiring merge, its date, the plan stem. A plan retires by
deleting its file on the base branch; the deleted blob carries `issue:`. An
issue a live plan still names is no row; an issue several plans retired gets its newest retiring merge; a `?` row is unreadable.

For each row still OPEN (`issue_read`), skip `human-review`, the label
`human`, a scout issue and a `defect:` whose body opens `blocking:`:

- A counting comment dated after the merge, or a `## Review` line of a
  workstream file on an unmerged branch, citing it still red (failing again,
  reproduced, "red on main") = STILL RED: comment `clerk: STILL RED — #<N>
  cited red since <merge>: <the line>`; leave it open. A footed comment is
  no citation.
- Nothing cites it: close it (`issue_write` `update`, `state: closed`,
  `state_reason: completed`), comment `clerk: RETIRED — plan <stem> merged
  in <merge> (<date>); nothing cites it red since`.
- Unreadable: leave it, name it in the report.

The listing does not filter closed issues (`issue_read` does); a closed issue is skipped; a sweep verdict counts against no batch.
