---
plan: docs-name-no-plan-stem
urgency: normal
agent: sonnet
effort: medium
needs: none
requirement: none
serves: all
issue: none
scope: shared:joharness.sh, .agents/harness/selftest/ci-graph-lint.sh, .agents/docs/orchestrated.md
---

## Goal

Shipped docs (`.agents/docs/`, `.claude/commands/`, `.claude/agents/`,
the harness `AGENTS.md`) sync into consumer repos, where this repo's plan
stems mean nothing. Plans already say it as a Trap ("shipped docs name no
plan stem"), but no check enforces it, and it has already decayed:
`orchestrated.md` says "The code half is a plan:
`role-start-repair-in-code`", and that plan retired on 2026-12-04. Gas City
stamps architecture docs "Last verified against code" for the same kind of
drift. Here the drift has one mechanical form, so a lint catches it: a
backticked plan stem after the word `plan` in a shipped doc.

## Scope

- `joharness.sh:lint_doc_refs` — over the same file list it builds, also
  grep `-nE` for `[Pp]lan:? \`[a-z0-9][a-z0-9-]*\`` and red each hit
  (`lint_red`): `<file>:<line>: names plan '<stem>' — shipped docs name no
  plan stem (consumers have none; it decays here): say what the rule is,
  not which plan builds it`. Hits on placeholders cannot match: `<` is
  outside the stem class. Put the new loop in its own helper
  `lint_doc_plan_stems`, called from `lint_doc_refs`.
- `.agents/docs/orchestrated.md` — the sentence "The code half is a plan:
  `role-start-repair-in-code`." Read whether `authority.sh`'s case
  (`.agents/harness/selftest/authority.sh`, "plan
  role-start-repair-in-code") shows the code half is built. If built,
  rewrite the sentence to say what the code now does (one sentence). If
  not, delete the sentence. Record which in `## Decisions`.
- `.agents/harness/selftest/ci-graph-lint.sh` — cases on a scratch repo's
  `.agents/docs/x.md`:
  1. ``is a plan: `foo-bar` `` → red naming `foo-bar`. FAILS ON BASE.
  2. ``plan `foo-bar` `` → red. FAILS ON BASE.
  3. ``plan `<stem>` `` → no red.
  4. ``a `plan:` line`` → no red.
  5. same text in `docs/x.md` (not shipped) → no red.

## Assumptions

- A1: one shipped doc names a plan stem today, and that plan is retired — evidence: `git grep -nE 'plan:? \`[a-z0-9][a-z0-9-]*\`' -- .agents/docs .claude .agents/harness/AGENTS.md` prints only `orchestrated.md` — confidence: high
- A2: `lint_doc_refs` runs inside `graph lint` in every `ci` — evidence: `joharness.sh:lint_graph` calls it — confidence: high
- A3: selftest code comments naming plans (`authority.sh`) are not shipped docs and stay — evidence: the lint's file list is `.md` only — confidence: high

## Out of scope

- Comments in `joharness.sh` or selftest topics that cite plan names: history, not shipped rules.
- A "Last verified" date stamp on docs: no mechanical reader.
- Research-file stems and issue numbers in docs.

## Acceptance

- `.agents/harness/selftest.sh` — 0 failed; the five cases in it.
- Fails without the fix: commit the build, then
  `git show "$(git merge-base HEAD origin/main)":joharness.sh > joharness.sh && .agents/harness/selftest.sh 2>&1 | grep -c '^  FAIL .*plan stem\|^  FAIL .*names plan'; git checkout HEAD -- joharness.sh`
  — 2 or more; quote them.
- `git grep -nE 'plan:? \`[a-z0-9][a-z0-9-]*\`' -- .agents/docs .claude .agents/harness/AGENTS.md` — no output.
- `./joharness.sh ci` — `ci: pass`; `./joharness.sh verify` — 0 failed.
- SHIPS: in a consumer after sync, `ci` reds a shipped doc that names a plan stem.

## Where to look

- `joharness.sh:lint_doc_refs` — file list, red helper.
- `joharness.sh:lint_red` — red line format.
- `.agents/docs/orchestrated.md:role-start-repair-in-code` — the stale line.
- `.agents/harness/selftest/authority.sh:role-start-repair-in-code` — what was built.
- `.agents/harness/selftest/ci-graph-lint.sh` — lint fixtures.

## Traps

- Plans `retire-outcome-trailer`, `finish-unmeasured-exit-75`,
  `audit-records-session-cost`, `verifier-tree-fence` and
  `finding-routes-no-body-only` also edit `joharness.sh`; plan
  `frozen-orchestrator-fence` edits `orchestrated.md`: merge `origin/main`
  in, never rebase.
- A consumer's own docs may hold stems: the lint reads only the shipped
  paths, as `lint_doc_refs` does.
