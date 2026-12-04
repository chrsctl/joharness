---
plan: finding-routes-no-body-only
urgency: normal
agent: opus
effort: high
needs: none
requirement: none
serves: all
issue: 826
scope: joharness.sh, .agents/harness/selftest/review.sh, .agents/harness/selftest/orchestrated.sh, .agents/docs/manager-reference.md, .agents/docs/leftover.md, .agents/docs/product.md, .agents/docs/glossary.md, .agents/harness/AGENTS.md, .claude/commands/manager.md, .claude/commands/clerk.md
---

## Goal

A manager's leftover work (a finding outside its item, an untested path, a
gap, an observation) can end with a merged pull request body as its only
record, and the queue never reads a merged body: dispatch reads plans and
requirements, the clerk reads open issues. The maintainer: "we don't want to
lose anything". After this plan, `PR body` routes nothing: every leftover
ends in an issue that stays open (`#<n>`, the clerk judges it) or a plan
file on the branch, and `ci` stage `finding routes` reds a `## Review`
verdict that cites only the body; the body may still repeat the line,
citing the number. Reported from a consumer (claims, not re-read here; the
build needs none of them): merged pull requests whose `## Review` lines read
`wontfix: <reason>; PR body` for a missing test on a permission path, a
behaviour contradicting its module's doc worded as an "observation", and an
unowned duplicate check. Issue #826 widens it, on the maintainer's order:
every role's body follows the same rule (text: `leftover.md`, one Loop
line), a dropped Acceptance line is judged by the gate, a red that passed
its paired run leaves a countable sighting, and an accepted divergence may
route to the repository's own ledger file (`ledger <path>`).

## Scope

- `joharness.sh:fr_routed` — one argument. Passes a verdict only when it
  (a) cites an issue (`fr_cites_issue`, unchanged), or (b) names a plan:
  new helper `fr_cites_plan`. `fr_cites_body` passes nothing any more, and
  `defect not filed` passes nothing either: delete `fr_defect_unfiled`.
  `fr_cites_plan`, on the verdict as written (case kept): a candidate is
  the word `plan` in any case, preceded by a character outside
  `[A-Za-z0-9]`, followed by spaces or tabs, an optional backtick, then a
  stem `[A-Za-z0-9][A-Za-z0-9_-]*` (longest match). Pass when for any
  candidate the stem is none of `RETIRED`, `README`, `TEMPLATE` and
  `git -C "$ROOT" cat-file -e "HEAD:docs/plans/<stem>.md"` succeeds.
- `joharness.sh:lint_finding_routes` — drop the `filed`/`was` bookkeeping.
  Delete `fr_defect_claim` (no caller remains). Which lines it judges, in
  this order:
  1. marker (`fb_marker`) is `wontfix`, or is `no-change` AND the line holds
     a `(no change` parenthetical in either case (`(No change` too). A
     `no-change` line without one (a `clean pass` line) is never judged.
     Verdict = from the LAST occurrence of the line's OWN marker text to
     the line's end: `(wontfix` for a `wontfix` line (today's cut), the
     last of `(no change` / `(No change` for a `no-change` line.
  2. canonical exemption first: split the canonical test out of
     `fr_out_of_item` into `fr_canonical` (same three patterns);
     `fr_canonical` true = skip the line, body cited or not.
     `fr_out_of_item` calls it, behaviour unchanged.
  3. a `wontfix` line is judged when `fr_out_of_item` OR `fr_cites_body`
     matches the verdict; a `no-change` line only when `fr_cites_body`
     matches. A verdict that says "PR body" declares a leftover by itself.
  4. judged and not `fr_routed` = named and counted, as today.
- `joharness.sh` texts, edited until true: the header comment above
  `fr_out_of_item` (routes are an issue or a plan; "a false red costs one
  issue bullet"), the comments above `fr_cites_issue` and `fr_routed`, the
  failure text. Failure text: keep the count line's wording
  (`out-of-item finding(s) recorded only here`), then say: route each to an
  issue or a plan on this branch (`manager-reference.md` § Lead), and
  `PR body alone is no route: no role reads a merged body again.`, with
  the example lines `(wontfix: pre-existing, filed #<n>)` and
  `(wontfix: outside this plan, plan <stem>)`. Drop the FIRST-defect
  paragraph. The pass text stays word for word.
- `.agents/harness/selftest/review.sh`, the `finding routes` block:
  - `routes`: r4 and r9 are now unrouted: count `10` becomes `12`, their two
    `refute`s become `expect`s, labels reworded, the commit message's "ten"
    too.
  - `routesdef`: r2, r3, r4, r5, r8 are now unrouted (`refute` →
    `expect`); r1, r6, r7 stay unrouted. Reword the eight labels to what
    they now pin (a body citation routes nothing, whatever the wording);
    the block comment likewise. `expect "and the failure names the case"
    "FIRST defect"` becomes an `expect` of `PR body alone is no route`.
  - `routesdef2`: r2 is now unrouted: the `expect` of the pass text becomes
    an `expect` of `r2: a second old bug`.
  - Every label, comment and fixture commit message in the `finding routes`
    block that the new rule makes false is reworded to what it now pins
    (among them the `routes` block comment "must name an issue or the PR
    body" and the `routesdef2` label and commit message). A reworded label
    is no flip; an assertion changing direction is, and Scope names each.
  - New branch `routesbody`, off `main`, adding `docs/plans/followup.md`
    and `docs/plans/RETIRED.md` (any content) and a workstream file with these lines; expectations
    beside each:
    - `- r1: a missing test (wontfix: needs a fixture of its own; PR body)` — unrouted. FAILS ON BASE.
    - `- r2: odd paging (no change: an observation; PR body)` — unrouted. FAILS ON BASE.
    - `- r3: odd paging (No change: an observation, in the pull request body)` — unrouted. FAILS ON BASE.
    - `- r4: an old leak (wontfix: pre-existing, plan followup)` — routed. FAILS ON BASE.
    - ``- r5: an old race (wontfix: pre-existing, in PR body, plan `followup`)`` — routed.
    - `- r6: an old bug (wontfix: pre-existing, plan nosuchstem)` — unrouted.
    - `- r7: an old nit (wontfix: pre-existing, plan RETIRED)` — unrouted (fails without the exclusion: the file exists).
    - `- r8: an old gap (wontfix: pre-existing, in PR body, filed #7)` — routed.
    - `- r9: a canonical gate (wontfix: canonical's file, in PR body)` — not judged (`upstream` routes it).
    - `- r11: a lost write (wontfix: pre-existing defect, defect not filed, in PR body)` — unrouted. FAILS ON BASE.
    - `- r12: a subplan followup note (wontfix: pre-existing, see subplan followup)` — unrouted.
    - `- r10: clean pass, nothing in the PR body` — not judged.
    - count line: `7 out-of-item finding(s) recorded only here` (r1, r2, r3, r6, r7, r11, r12; `9` with r13 and r16 below).
- `.agents/harness/selftest/orchestrated.sh` — three needles pin text this
  plan rewrites: `"goes in your pull request body"` (label "and where a lead
  with no stem goes instead") becomes the new sentence's needle, `is no
  record: file it`; `"ONE issue per session"` (label "and capped at one per
  session") becomes `ONE \`defect:\` issue per session`; the `expect` with needle `"defect not filed:"` KEEPS its needle (step
  2's block line still carries it), its label reworded to "and a blocking
  defect's failed filing blocks on github:"; ONE `expect` is added after
  it, label "and a non-blocking one becomes a plan, never a body line",
  needle `in the leftover plan file`, which step 5's new text carries. Each needle sits on ONE line of `manager-reference.md` (`expect`
  greps per line). No other edit there.
- `.agents/docs/manager-reference.md` — name no plan stem and no consumer
  pull request number: the file ships.
  - § Lead, first paragraph and "The gate checks the citation" paragraph
    and its two bullets and the "Why:" paragraph: rewrite to the rule above
    (routes: `#<n>` or `plan <stem>`; `PR body` cited alone reds on any
    `wontfix` or `(no change` line, a canonical finding excepted: `upstream`
    routes it; the gate still reads `## Review` only, never the body).
  - § Lead, new procedure, **Leftover**:
    - What counts: anything the pull request body or the final report would
      call left open, not done, not fixed here, not filed, not tested, a
      gap, a follow-up or an observation. Each gets a `## Review` line
      FIRST, verdict citing its route; body and report lines repeat `rN`
      and the route. A decline on merit inside the item (`wontfix: costs
      more than it catches`) is a decision, not a leftover: no route, and
      no "left open" line anywhere.
    - Route, first that fits: a defect that reproduces = § Defect. An
      undone part of the plan's own `issue: N` = verdict cites `#N`, § Plan
      issue's `Refs #N` and `not done:` comment carry it, nothing new is
      filed. Work the manager can scope = a plan file, verdict `plan
      <stem>`: on this branch, or its own plan-only pull request merged and
      the base merged in before the retire commit (the gate reads HEAD's
      tree), or a plan already on the base whose `## Scope` the manager
      read and found to cover it. Everything else = the leftover issue.
    - The leftover issue: ONE per item (`issue_write` `create`), before the
      retire commit: title `leftover: <item stem>: <n> open point(s)`; body
      = one bullet per leftover: its `rN`, what is open, the evidence
      (`path:symbol` or command), why this item did not do it; last line
      your branch; no labels. Each such verdict cites that `#<n>`; pull
      request body `Refs #<n>`.
    - An issue this pull request closes is no route: a verdict never cites
      a `Closes` target; that issue goes `Refs` (§ Plan issue) or the
      leftover goes elsewhere.
    - `issue_write` fails: the leftovers become a plan file on this branch
      (`docs/plans/<item stem>-leftover.md`, `/plan`, `agent: sonnet`,
      Scope = the bullets), verdicts `plan <item stem>-leftover`. Never
      fall back to the body. A `plan: fast` branch may add no plan (`ci`
      stage `fast lane`): there it blocks, `github: leftover not filed:
      <error, 40 chars>`, the bullets under `## Blockers`.
  - § Lead, last paragraph: "A lead with no such stem (an issue, a merged
    item, the harness) goes in your pull request body instead" becomes: "A
    lead with no such stem (an issue, a merged item, the harness) is no
    record: file it as a leftover (above)".
  - § Defect step 3: "ONE issue per session" becomes "ONE `defect:` issue
    per session". Step 4: an unmatched second or later defect is a bullet
    in the leftover issue (§ Lead), never body only. Step 5: a non-blocking defect whose `issue_write` fails
    is a bullet (command, output, sha) in the leftover plan file, verdict
    `plan <item stem>-leftover`; the `defect not filed` body route is gone.
    Step 2's blocking `github: defect not filed:` stays word for word
    (`orchestrated.sh` pins `defect not filed:`).
  - § Challenge: "Any other open finding: `wontfix: PR body`" becomes "Any
    other open finding: a leftover (§ Lead)".
- `.claude/commands/manager.md` — the "A LEAD, when you have one"
  paragraph only: "is filed (§ Defect, when it reproduces) or goes in your
  PR body, and its `wontfix` cites `#<n>` or `PR body`" becomes text saying:
  filed or planned, pointer written exactly `ref § Lead.` (the selftest
  accepts a section name only when a period follows it), its verdict cites `#<n>` or
  `plan <stem>`, `PR body` alone reds. The file must NOT grow by one net
  byte: `wc -c` is 10278, the reading-budget bound 10279. Replacement no
  longer than the text replaced; trim inside that paragraph only.

### From issue #826 (the maintainer's order: one plan, built at opus)

- `.agents/docs/leftover.md` — NEW, ships. Every role's rule, caveman
  style, at most 60 lines. Sections:
  - **Rule.** A line in any pull request body or final report that says
    left open, not done, not fixed here, not filed, not tested, no plan
    owns it, or flagged for a human cites ON THAT LINE an open issue
    (`#<n>`) this pull request does not close, or `plan <stem>`. No route
    yet = route first, then write the line. `Closes #N` only when what N
    names is gone: a workaround = `Refs #N`, the rest a leftover. Body-only = lost: the queue
    reads plans and open issues, never a merged body.
  - **Routes**, first that fits, one destination per kind so issues stay
    few: a defect that reproduces on `origin/main` = a `defect:` issue
    (`manager-reference.md` § Defect); a red outside the diff that passed
    its paired run = a sighting (below); a decision a human must take = an
    issue carrying a `decision needed:` comment and `human-review`
    (`manager-reference.md` § Question, steps 2–3); a harness finding made
    in a consumer = canonical's (`feedback.md` §4, `/upstream-report`); an
    accepted divergence the repository already keeps in a ledger file =
    verdict `ledger <path>`; everything else = the ONE `leftover:` issue
    of the item, or a plan file.
  - **Roles with no workstream file** (clerk, retro, surveyor,
    upstream-report, a plan-only pull request): same rule, same routes;
    their one issue is titled `leftover: <branch>: <n> open point(s)`.
  - **Never a leftover:** a check the Loop requires and the session did
    not run. Run it or do not merge; a body never reports one as not run.
  - **A dropped Acceptance line** is a leftover: its `## Review` verdict
    cites the route, and a plan with `issue: N` goes `Refs #N`.
  - **Sightings.** A red outside the diff, green on the paired
    `origin/main` run and green alone: search open issues for title
    `flaky: <test or command>`. Found = ONE comment `sighting: <branch>
    <sha>: <command>: <symptom, one line>`. None = create it, title
    `flaky: <test or command>: <symptom>`, body = that sighting line, no
    labels. The clerk skips a `flaky:` issue holding fewer than 3
    `sighting:` lines (body and comments, footed ones count here),
    uncounted, report line `held: sightings <k>/3`; at 3 it is taken as a
    `defect:` issue is.
- `.agents/harness/AGENTS.md`, Loop step 7 — ONE added line, at most 200
  bytes (`wc -c` is 6879, reading-budget bound 7228): left open, not done
  or not filed = route it before the pull request opens, cited on its body
  line (`.agents/docs/leftover.md`); body-only = lost.
- `.agents/docs/product.md`, Measuring a head, first bullet — one added
  sentence: green on `origin/main` and green alone = a sighting
  (`leftover.md`), never nothing.
- `.claude/commands/clerk.md` §2 skip list — one bullet, at most 100 bytes
  (headroom 113): a `flaky:` issue under 3 sightings
  (`.agents/docs/leftover.md`).
- `.agents/docs/manager-reference.md` § Lead — the Leftover procedure above
  opens by pointing at `leftover.md` for the rule and routes, and keeps
  only what is the manager's (the `## Review` line first, the one issue
  per item, own `issue: N`, the `issue_write` fallback).
- `joharness.sh:lint_finding_routes`, two more mechanical pieces:
  - trigger `fr_cites_acceptance`: a `wontfix` verdict holding the word
    `acceptance` (any case, non-alphanumeric on both sides) is judged like
    a body citation.
  - route `fr_cites_ledger`, accepted by `fr_routed`: the word `ledger`
    (any case, a character outside `[A-Za-z0-9]` before it), spaces or
    tabs, an optional backtick, then a path `[A-Za-z0-9._/-]+` (trailing
    dots stripped) not under `docs/handover/` for which
    `git -C "$ROOT" cat-file -e "HEAD:<path>"` succeeds.
  - `routesbody` gains (count line becomes `9`):
    - `- r13: env unset case (wontfix: the plan's acceptance line is not built)` — unrouted. FAILS ON BASE.
    - `- r14: env unset case (wontfix: acceptance line not built, filed #9)` — routed.
    - `- r15: a known divergence (wontfix: pre-existing, ledger docs/plans/followup.md)` — routed. FAILS ON BASE.
    - `- r16: a known divergence (wontfix: pre-existing, ledger docs/nosuch.md)` — unrouted.
  - failure text adds the example `(wontfix: accepted divergence, ledger <path>)`.
- `.agents/docs/glossary.md` — one row, in the file's own format:
  `leftover` has two meanings and the row says which is which: a dispatch
  ROW state (a branch whose item is gone, `joharness.sh`, unchanged) and a
  leftover FINDING (`leftover.md`). Docs this plan writes say "leftover
  issue", "leftover plan" or "a leftover" for the finding, never "leftover
  row" or "leftover branch". Check `ci`'s glossary stage stays green.

## Assumptions

- A1: `fr_routed` passes `PR body` for any non-defect verdict, and for a defect after an earlier filed one — evidence: `joharness.sh:fr_routed` — confidence: high
- A2: `lint_finding_routes` skips every wontfix line `fr_out_of_item` does not match, so an in-item-worded `wontfix: …; PR body` is never judged — evidence: `joharness.sh:lint_finding_routes`, the `fr_out_of_item "$verdict" || continue` line — confidence: high
- A3: no harness command reads a pull request body, so "a body line has a `## Review` line" cannot be a gate — evidence: `.agents/harness/AGENTS.md`, "Harness commands never call the GitHub API" — confidence: high
- A4: the clerk needs no change: it takes any issue by a write-access author oldest-first, checks each claim, and writes one plan for what holds (HOLDS, or NARROWER when a bullet does not) — evidence: `.claude/commands/clerk.md:## 3. Verify, then decide` — confidence: medium
- A5: the manager's own plan file is deleted by the retire commit, so `plan <own stem>` cannot pass after retire — evidence: `.agents/harness/AGENTS.md`, "LAST commit before the PR opens deletes" — confidence: high
- A6: `manager.md` has one byte of reading budget left and `manager-reference.md` is unbounded — evidence: `wc -c .claude/commands/manager.md`, `.agents/harness/selftest/reading-budget.sh:rb_bound manager.md` — confidence: high
- A8: `.agents/harness/AGENTS.md` has 349 bytes of reading budget left, `clerk.md` 113 — evidence: `wc -c` on each, `.agents/harness/selftest/reading-budget.sh:rb_bound` — confidence: high
- A7: `fr_defect_claim` has no caller outside `fr_routed` and `lint_finding_routes` — evidence: `grep -n fr_defect_claim joharness.sh` — confidence: high

## Out of scope

- A gate that reads the pull request body or the final report. A3: git has
  neither. The rule is text plus the widened `## Review` gate.
- A gate on other roles' pull request bodies: they write no workstream
  file, so the rule for them is `leftover.md` and the Loop line, text only.
- Edits to `retro.md`, `retro-audit.md`, `upstream-report.md`, `plan.md`,
  `feedback.md`: the Loop line reaches every role.
- `.agents/harness/selftest/reading-budget.sh`: no bound raised.
- A knob for the sightings count, a sightings ledger file, a harness
  command counting sightings: the count is the clerk's read of one issue.
- Refusing `Closes #N` mechanically, or detecting a workaround merged as
  a fix: both need the GitHub API or judgement; text rule only.
- Scanning `## Decisions`, `next:` or worker returns for "left open"
  wording: prose guessing with no measured false-red rate.
- A label for leftover issues. The title prefix is the marker, as
  `defect:` and `scout:` are.
- One issue per leftover. Noise bound: one `leftover:` issue per item.
- Routing in-item declines on merit: decisions, they stay in `## Review`.
- A check that a cited issue is open: needs the GitHub API.
- `.agents/docs/feedback.md` §8 ("no path-keyed destination can reach"): it
  speaks of feedback keyed by path, still true.
- Issue #826's three tooling reports (`review` 30 min silent, `feedback`
  hanging, `finish` leaving processes): unmeasured here, not built. So the
  pull request says `Refs #826`, never `Closes`, and its comment names
  `not done: the three tooling reports` (§ Plan issue): the issue stays
  open for the clerk.
- Syncing to consumers, filing any consumer's leftovers, any `.github`,
  `joharness.conf` or `.claude/settings.json` edit.

## Acceptance

- `.agents/harness/selftest.sh` — last line counts 0 failed; a red names
  its case. The `routesbody` cases and topic `reading budget` are in it.
- Fails without the fix. Commit the build first. Then
  `git show "$(git merge-base HEAD origin/main)":joharness.sh > joharness.sh
  && .agents/harness/selftest.sh; git checkout HEAD -- joharness.sh` —
  the run is red and names all seven cases marked FAILS ON BASE (r1, r2, r3, r4, r11, r13,
  r15 of `routesbody`);
  `git status --short joharness.sh` prints nothing after. Quote the red
  lines in the workstream file.
- ``git grep -n -F -e 'or `PR body`' -e 'goes in your pull request body' -e 'wontfix: PR body' -e 'body under `defect not filed' -- .claude/commands/manager.md .agents/docs/manager-reference.md``
  — no output; a printed line is text still routing to the body. (Today:
  five lines or more.)
- ``git grep -c -F 'plan <stem>' -- .claude/commands/manager.md`` — prints
  `.claude/commands/manager.md:1` or more; no output = the role text was
  not edited.
- `wc -c < .claude/commands/manager.md` — at most 10278 (no growth; 10280 reds
  topic `reading budget`).
- `wc -l < .agents/docs/leftover.md` — at most 60; `git grep -c -F 'leftover.md' -- .agents/harness/AGENTS.md .claude/commands/clerk.md .agents/docs/product.md .agents/docs/manager-reference.md` — four lines, each count 1 or more; a missing file = that role never learns the rule.
- `./joharness.sh ci` — last line `ci: pass`; `ci: FAIL` names the stage.
- `./joharness.sh verify` — 0 failed in the count the layer prints; a
  failure prints its case name.
- SHIPS: in a consumer after sync, a branch whose workstream file holds
  `- r1: x (wontfix: pre-existing, in PR body)` gets `ci` red on stage
  `finding routes`, the line named; with `, filed #1` appended, green.

## Where to look

- `joharness.sh:fr_routed` — the route test.
- `joharness.sh:lint_finding_routes` — line selection, failure text.
- `joharness.sh:fr_out_of_item` — holds the canonical test to split out.
- `joharness.sh:fr_cites_body` — the body matcher, now a trigger.
- `joharness.sh:fr_defect_unfiled` — deleted with its route.
- `joharness.sh:fb_marker` — `wontfix` / `no-change` markers.
- `.agents/harness/selftest/review.sh:ci_routes` — the fixtures.
- `.agents/harness/selftest/orchestrated.sh:mgrreftext` — the three needles.
- `.agents/harness/selftest/reading-budget.sh:rb_bound manager.md` — the bound.
- `.agents/docs/manager-reference.md:## Lead` — rule text.
- `.agents/docs/manager-reference.md:## Defect` — steps 3–5.
- `.agents/docs/manager-reference.md:## Challenge` — "Any other open finding".
- `.agents/docs/manager-reference.md:## Plan issue` — the own-issue route.
- `.claude/commands/manager.md:A LEAD, when you have one` — role text.
- `.agents/docs/product.md:## Measuring a head` — the paired-run rule.
- `.agents/harness/AGENTS.md:7. **Finish.**` — where the Loop line goes.
- `.claude/commands/clerk.md:## 2. Read` — the skip list.
- `.agents/docs/manager-reference.md:## Question` — the human-flag route.

## Traps

- Test for a fix must FAIL without it: Acceptance names the cases.
- The guess leans red: a false red costs one issue bullet, a false green
  loses the finding. Add no exemption to quiet a fixture.
- Never skip or weaken a selftest case to get green: every flipped
  assertion is named in Scope; any other flip is a finding.
- Never raise a reading-budget bound to fit this text.
- `.agents/harness/` names no specific environment; shipped docs name no
  plan stem and no consumer's pull request.
- Harness commands never call the GitHub API: `fr_cites_plan` reads git's
  tree, nothing else.
- Your own leftovers follow the new rule: this branch's `ci` runs the new
  gate on its own workstream file.
