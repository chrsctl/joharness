---
plan: finding-routes-no-body-only
urgency: normal
agent: sonnet
effort: high
needs: none
requirement: none
serves: all
issue: none
scope: joharness.sh, .agents/harness/selftest/review.sh, .agents/docs/manager-reference.md, .claude/commands/manager.md, .claude/commands/clerk.md
---

## Goal

A manager's leftover work (a finding outside its item, an untested path, a
gap, an observation) can end with a merged pull request body as its only
record. No role reads a merged body again: dispatch reads plans and
requirements, the clerk reads open issues. So it is lost. The maintainer:
"we don't want to lose anything". After this plan, `PR body` alone routes
nothing: every leftover ends in an issue (`#<n>`, the clerk judges it) or a
plan file in the pull request, and `ci` stage `finding routes` reds a verdict
that cites only the body. The body may still repeat the line, citing the
number.

Reported from a consumer (claims, not re-read here; the builder needs none
of them): three merged pull requests on 2026-12-04 whose `## Review` lines
read `wontfix: <reason>; PR body` — a missing differential test on a
permission path, a behaviour contradicting its module's doc worded as an
"observation", a duplicate check "pre-existing, not this plan's" — plus one
"Left open" body line with no `## Review` line at all.

## Scope

- `joharness.sh:fr_routed` — passes a verdict only when it (a) cites an
  issue (`fr_cites_issue`, unchanged), or (b) says `defect not filed` or
  `leftover not filed` (widen `fr_defect_unfiled`), or (c) names a plan:
  the words `plan <stem>` where `docs/plans/<stem>.md` exists in HEAD's tree
  (`git cat-file -e HEAD:docs/plans/<stem>.md`) and `<stem>` is none of
  `TEMPLATE`, `RETIRED`, `README`. `PR body` (`fr_cites_body`) passes
  nothing any more, alone or after an earlier filed defect: drop the second
  argument and the `filed`/`was` bookkeeping in `lint_finding_routes`.
  Delete a helper left with no caller.
- `joharness.sh:lint_finding_routes` — which lines it judges widens. Today:
  `wontfix` lines whose verdict `fr_out_of_item` matches. New: those, PLUS
  every `wontfix` or `no-change` line (`fb_marker`) whose verdict
  `fr_cites_body` matches, out-of-item wording or not: a verdict that says
  "PR body" declares a leftover by itself. The `canonical` exemption inside
  `fr_out_of_item` keeps winning for both (a canonical finding routes
  through `upstream`). For a `no-change` line the verdict is the trailing
  `(no change…` parenthetical, cut as the `(wontfix` one is. Pass text,
  count line and the header comment above `fr_out_of_item` stay true;
  failure text becomes: route each to an issue (`filed #<n>`) or a plan in
  this pull request (`plan <stem>`), `PR body` alone is no route, and the
  two example lines show those two forms.
- `.agents/harness/selftest/review.sh` — the `finding routes` block. Existing
  fixtures change meaning: `routes` r4 and r9 are now unrouted (count 10 →
  12, their two `refute`s become `expect`s); `routesdef` r2, r3, r4, r8 are
  now unrouted, r5 stays routed; `routesdef2` r2 is now unrouted (its
  `expect` of the pass text becomes an `expect` of `r2: a second old bug`).
  New cases: an in-item wontfix citing only the body (`wontfix: needs a
  fixture of its own; PR body`) is unrouted; a `no change: an observation;
  PR body` line is unrouted; `wontfix: pre-existing, plan <stem>` is routed
  when the branch adds `docs/plans/<stem>.md` and unrouted when no such file
  exists; `plan TEMPLATE` is unrouted; `leftover not filed` is routed; body
  plus issue (`in PR body, filed #7`) is routed. The new cases must fail on
  the base's `joharness.sh`.
- `.agents/docs/manager-reference.md` § Lead — rewrite the routing sentences
  and "The gate checks the citation" paragraph to the rule above. New
  procedure, placed in § Lead:
  - ONE leftover issue per pull request (`issue_write` `create`), before the
    retire commit, when at least one leftover is not a defect § Defect
    files and not in a plan: title `leftover: <item stem>: <n> open
    point(s)`; body = one bullet per leftover: its `rN`, what is open, the
    evidence (`path:symbol` or command), why this item did not do it, your
    branch; no labels. Every such `## Review` verdict cites that one `#<n>`.
    Pull request body: `Refs #<n>`, never `Closes`.
  - A leftover the manager can already scope = a plan file in the pull
    request instead (`manager.md`: follow-up work that must outlive the
    session), verdict `plan <stem>`. An existing plan on the base that
    already covers it: verdict names that plan; the manager checked its
    `## Scope` says so.
  - What counts: anything the pull request body or the final report would
    call left open, not done, not tested, a gap, a follow-up or an
    observation. Each gets a `## Review` line FIRST (`rN: … (wontfix: …,
    filed #<n>)`); body and report lines cite `rN` and `#<n>`. A decline on
    merit inside the item (`wontfix: costs more than it catches`) is a
    decision, not a leftover: no route, and no "left open" line anywhere.
  - `issue_write` fails: text goes in the body under `leftover not filed:
    <error, 40 chars>`, verdict says `leftover not filed`, the final report
    line names it. Never block for it.
  § Defect step 4: an unmatched second or later defect is no longer body
  only; it is a bullet in the leftover issue (file one if none), verdict
  cites it. Step 3's "ONE issue per session" becomes one `defect:` issue
  plus at most one `leftover:` issue. § Challenge, "Any other open finding:
  `wontfix: PR body`" becomes the leftover issue. Name no plan stem and no
  consumer pull request number: the file ships.
- `.claude/commands/manager.md` — the "A LEAD, when you have one" paragraph:
  "or goes in your PR body, and its `wontfix` cites `#<n>` or `PR body`"
  becomes: filed (§ Defect when it reproduces, else the leftover issue,
  ref § Lead) or planned, and its verdict cites `#<n>` or `plan <stem>`;
  `PR body` alone reds `finding routes`. One added rule line at step 7:
  nothing is "left open" in the body or final report without a `## Review`
  line citing where it lives on.
- `.claude/commands/clerk.md` §3 — one sentence: an issue titled
  `leftover:` is a manager's open points, one bullet each; verify each
  bullet as its own claim, NARROWER is the usual verdict, `urgency: normal`.
  No other clerk change: it is taken oldest-first like any issue.

## Assumptions

- A1: `fr_routed` passes `PR body` for any non-defect verdict, and for a defect after an earlier filed one — evidence: `joharness.sh:fr_routed` — confidence: high
- A2: `lint_finding_routes` skips every wontfix line `fr_out_of_item` does not match, so an in-item-worded `wontfix: …; PR body` is never judged — evidence: `joharness.sh:lint_finding_routes`, the `fr_out_of_item "$verdict" || continue` line — confidence: high
- A3: no harness command reads a pull request body, so "a body line has a `## Review` line" cannot be a gate — evidence: `.agents/harness/AGENTS.md` step 7, "Harness commands never call the GitHub API" — confidence: high
- A4: the clerk needs no marker beyond the title prefix: it takes any issue by a write-access author oldest-first and already splits a multi-part issue with NARROWER — evidence: `.claude/commands/clerk.md` §2, §3 — confidence: medium
- A5: the manager's own plan file is deleted by the retire commit, so `plan <own stem>` cannot pass (c) after retire — evidence: `.agents/harness/AGENTS.md` step 7, "LAST commit before the PR opens deletes" — confidence: high
- A6: no other text tells a role that `PR body` routes a finding — evidence: `git grep -n -i 'PR body\|pull request body' -- joharness.sh .agents/docs .claude .agents/harness` (re-run; fix a hit this plan missed, inside the declared scope, else record it) — confidence: medium

## Out of scope

- A gate that reads the pull request body or the final report. A3: git has
  neither. The rule is text plus the widened `## Review` gate.
- Scanning `## Decisions`, `next:` or worker returns for "left open"
  wording. Prose guessing with no measured false-red rate; § Lead's
  existing rule (a defect noticed elsewhere gets its own `## Review` line)
  is widened in text only.
- A new label for leftover issues. The title prefix is the marker, as
  `defect:` and `scout:` are; a label needs a write per repository and the
  clerk does not read labels for this.
- One issue per leftover. Noise: at most one `leftover:` issue per pull
  request, bullets inside.
- Routing in-item declines on merit. They are decisions, recorded in
  `## Review`, and stay there.
- Syncing to consumers, filing the consumer's three leftovers, any
  `.github`, `joharness.conf` or `.claude/settings.json` edit.
- `.claude/agents/verifier.md`, retro-audit sampling of merged bodies:
  a separate plan if the text rule proves not enough.

## Acceptance

- `.agents/harness/selftest.sh` — 0 failed, the new `finding routes` cases
  included.
- With the base's `joharness.sh` alone (`git show origin/main:joharness.sh >
  joharness.sh`, new selftest kept): the new cases fail, among them "an
  in-item wontfix citing only the PR body is unrouted". Restore after.
- `git grep -n "or \`PR body\`" -- .claude/commands/manager.md .agents/docs/manager-reference.md`
  — no output.
- `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — 0 failed.
- SHIPS: in a consumer after sync, a branch whose workstream file holds
  `- r1: x (wontfix: pre-existing, in PR body)` gets `ci` red on stage
  `finding routes`, the line named; with `, filed #1` appended, green.

## Where to look

- `joharness.sh:fr_routed` — the route test.
- `joharness.sh:lint_finding_routes` — line selection, failure text.
- `joharness.sh:fr_out_of_item` — the canonical exemption to keep first.
- `joharness.sh:fr_cites_body` — the body citation matcher, now a trigger.
- `joharness.sh:fb_marker` — `wontfix` / `no-change` markers.
- `.agents/harness/selftest/review.sh:ci_routes` — the fixtures to change.
- `.agents/docs/manager-reference.md:## Lead` — rule text.
- `.agents/docs/manager-reference.md:## Defect` — steps 3–5.
- `.agents/docs/manager-reference.md:## Challenge` — "Any other open finding".
- `.claude/commands/manager.md:A LEAD, when you have one` — role text.
- `.claude/commands/clerk.md:## 3. Verify, then decide` — the one sentence.

## Traps

- Test for a fix must FAIL without it: run the new cases on the base's
  `joharness.sh` and quote the red.
- The guess leans red: a false red costs one issue line, a false green
  loses the finding. Do not add an exemption to quiet a fixture.
- `.agents/harness/` names no specific environment; shipped docs name no
  plan stem and no consumer's pull request.
- Harness commands never call the GitHub API: the plan-stem test reads
  git's tree, nothing else.
- Never skip or weaken an existing selftest case to get green: each changed
  `refute` → `expect` is named in Scope; any other flip is a finding.
- Your own leftovers follow the new rule: this branch's `ci` runs the new
  gate on its own workstream file.
