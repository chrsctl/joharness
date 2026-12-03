---
research: clerk-withdrawn-plan-noop-order
urgency: normal
agent: sonnet
effort: medium
graduates: .claude/commands/clerk.md
---

## Question

Does the clerk cadence read a clerk branch with no net change as `ended`
when its no-op record was pushed BEFORE the branch's last commit, or does
it read it as IN FLIGHT for the full `JOHARNESS_CLERK_STALE_HOURS`?

## Echo

`.claude/commands/clerk.md` §1 says that an unmerged clerk branch reads IN
FLIGHT until it goes stale, or "until a later no-op record lands while it
carries no net change (`ended`)". A clerk that pushes a plan and then takes
it back (§1 says push once the first plan is committed; §4 says no plans
means push `clerk-noop-<stamp>`) has nothing that tells it in which order
to push the withdrawal and the no-op record. If the record goes first, the
branch is a finished pass with no net change, yet it holds the cadence
closed for 24 h. That blocks every clerk run in that window, including one
called for a `blocking:` issue that is not titled `defect:`.

## Sweep

`goal-directed`: one consumer incident, measured on refs. Plus a grep of
canonical for any rule on the order of these pushes.

## What would settle it

The consumer's `./joharness.sh role clerk` reading IN FLIGHT while (a) the
branch's net diff is empty, (b) the session that pushed it has ended, and
(c) a no-op record exists whose stamp is earlier than the branch tip. That
would show the order decides the verdict. If instead it read `ended`, the
answer is no, and something else is holding the cadence.

## Method

In consumer `chrsctl/gx`, 2026-12-03 ~06:05 UTC, a full clone (`git fetch
--unshallow origin` first; with a shallow clone the prelude prints
`cadence : UNREADABLE`):

```
timeout 600 ./joharness.sh role clerk | tail -15
git log -1 --format='%h %cI' origin/clerk-2026-12-03
git log -1 --format='%h %cI' origin/clerk-noop-20261203T052804Z
git diff --quiet origin/clerk-2026-12-03~2 origin/clerk-2026-12-03 && echo empty
grep -n -iE 'ended|no-op record' .claude/commands/clerk.md   # in canonical
```

## Findings

- **The cadence reads a finished, net-empty clerk branch as IN FLIGHT.**
  `./joharness.sh role clerk` printed:
  `cadence : IN FLIGHT, so none is due. Clock: not-due 0h since the last
  clerk pass found nothing to plan (clerk-noop-20261203T052804Z) (of 24h)`
  and `clerk-2026-12-03  tip-0h  in-flight`, then ended
  `STOP: cadence : IN FLIGHT …`.
- **The branch carries no net change.** It holds two commits:
  `ab1177cf3 clerk: plan for issue 2372` at 05:25:21Z, then
  `356fac05d clerk: withdraw the plan for 2372 …` at 05:28:29Z.
  `git diff --quiet` from its base `b4fec9001` to its tip printed `empty`.
- **The no-op record came 25 s before the branch tip.** The record is named
  `clerk-noop-20261203T052804Z` (05:28:04Z) and points at `b4fec9001`, an
  ancestor of `origin/main`. The tip of the branch, `356fac05d`, is
  05:28:29Z. So the record is not "later", and `ended` never fires.
- **The session that pushed it had finished.** `get_session` on that
  clerk's session returned `SESSION_STATUS_IDLE`, `status_bucket`
  COMPLETED, with the summary "clerk pass no-op: #2372 verdict posted".
- **Cost.** A clerk ordered for a `blocking:` issue (consumer #2375, title
  not `defect:`, so the `yielded` path does not apply) stopped at the
  prelude 35 min after that pass ended. The cadence stays closed until
  about 2026-12-04 05:28Z, the 24 h stale limit. The consumer cannot end the
  branch: `git push --delete` is human-only.
- **Canonical has no rule that orders the two pushes.** In canonical
  `aa8cd9c`, `grep -n -iE 'ended|no-op record' .claude/commands/clerk.md`
  matches only §1 lines 32-33, the `ended` definition. §4 ("No plans
  written … push `clerk-noop-…`, report, exit") does not mention a clerk
  branch that has already been pushed.

## Consequence for the queue

Fix one of these two, canonical's choice:

1. `.claude/commands/clerk.md` §4: a clerk whose branch is already pushed
   and ends with no plan pushes the branch's final commit FIRST, and the
   `clerk-noop-…` record after it. This is a one-line ordering rule.
2. The cadence reader: read `ended` when the branch carries no net change
   and ANY no-op record is newer than the branch's first commit (its cut
   from the base), not newer than its tip. With this, the order of the
   pushes no longer matters.

Option 2 removes the failure; option 1 only documents how to avoid it.

## Verification

Not yet verified from a second context. The consumer session that filed
this report made the measurements above.

## Graduates to

`.claude/commands/clerk.md`, because §1 defines `ended` and §4 owns the
no-op push. If canonical picks option 2, the cadence reader's own `.md`
doc changes as well.
