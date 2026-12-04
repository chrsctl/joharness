# Leftover

Every role's rule for work a pull request leaves open. Manager's part:
`manager-reference.md` § Lead.

## Rule

A line in any pull request body or final report that says left open, not
done, not fixed here, not filed, not tested, no plan owns it, or flagged for
a human cites ON THAT LINE an open issue (`#<n>`) this pull request does not
close, a plan in HEAD's tree (`plan <stem>`, on this branch or already on the
base), or the repository's ledger file (`ledger <path>`). No route yet =
route first, then write the line. `Closes #N` only when what N names is
gone: a workaround = `Refs #N`, the rest a leftover. Body-only = lost: the
queue reads plans and open issues, never a merged body.

## Routes

First that fits, one destination per kind, so issues stay few:

- defect that reproduces on `origin/main` = a `defect:` issue
  (`manager-reference.md` § Defect);
- red outside the diff that passed its paired run = a sighting (below);
- decision a human must take = an issue carrying a `decision needed:`
  comment and `human-review` (`manager-reference.md` § Question, steps 2–3);
- harness finding made in a consumer = canonical's (`feedback.md` §4,
  `/upstream-report`);
- accepted divergence kept in the repository's ledger file, already on the
  base branch = verdict `ledger <path>`: a `.md` whose file name says ledger,
  findings or divergences, outside `docs/{plans,handover,product,research}/`;
- everything else = the ONE `leftover:` issue of the item, or a plan file.

## Roles with no workstream file

Clerk, retro, surveyor, upstream-report, a plan-only pull request: same
rule, same routes. Their one issue is titled
`leftover: <branch>: <n> open point(s)`.

## Never a leftover

A check the Loop requires and the session did not run. Run it or do not
merge; a body never reports one as not run.

## A dropped Acceptance line

Is a leftover: its `## Review` verdict cites the route; `issue: N` = `Refs #N`.

## Sightings

Red outside the diff, green on the paired `origin/main` run and green
alone: search open issues for title `flaky: <test or command>`.

- Found = ONE comment
  `sighting: <branch> <sha>: <command>: <symptom, one line>`.
- None = create it, title `flaky: <test or command>: <symptom>`, body =
  that sighting line, no labels.

Clerk skips a `flaky:` issue holding fewer than 3 `sighting:` lines (body
and comments, footed ones count here), uncounted, report line
`held: sightings <k>/3`. At 3 it is taken as a `defect:` issue is.
