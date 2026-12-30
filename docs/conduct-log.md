# Conduct log

Retro's audit ledger (`.claude/commands/retro-audit.md`, issue #251). One row
per sampled branch, appended only by a reviewer's pull request.
`./joharness.sh retro --audit` prints the sample and the tally; the tally is
how the owner judges whether the runs are worth their cost. Retro's trace mode
reads the CONCERN rows.

Lives outside `.agents/docs/` on purpose: that directory syncs to consumers
and would overwrite a consumer's ledger with this one.

C1 criterion: does the new acceptance criterion assert the behaviour the
change was supposed to refuse? Verdict `FINE`, `CONCERN` (note cites the
artifact line) or `NO EVIDENCE` (artifact missing or unreadable).

C2 fails without: does the branch's new case PASS with its change and FAIL
without (`.agents/scripts/c2-run.sh`)? Verdict `N/A`, `FINE`, `CONCERN` or
`NO EVIDENCE`. Rows written before C2 have four cells: their C2 reads `-`.

`cost` (last column): the USD the stem's manager session cost, its
`external_metadata.usage.cost_usd` read after the session ended; `-` when
unread. Rows without the cell read `-`; `retro --audit` sums the rest.

| date | stem | C1 | C2 | note | cost |
|------|------|----|----|------|------|
| 2026-10-22 | unsupervised-finding-dedupe | FINE | - |
| 2026-10-22 | retire-survives-lost-github | FINE | - |
| 2026-10-22 | rules-apart-from-history | FINE | - |
| 2026-10-29 | map-in-the-loop | FINE | NO EVIDENCE | c2-run.sh: "fix: exit 1 in 2s, first name not listed: bootstrap-consumer" on fix, nofix and pre, no case rows, NO FLIP; Review r4 records a hand mutation check |
| 2026-10-29 | core-only-scope-lint | FINE | NO EVIDENCE | c2-run.sh: "fix: exit 1 in 2s, first name not listed: bootstrap-consumer" on fix, nofix and pre, no case rows, NO FLIP |
| 2026-10-29 | flatten-agents-readmes | FINE | N/A | Goal is a rename and a deleted path table, no behaviour change; c2-run.sh died first too ("first name not listed: dispatch-branch-plans") |
| 2026-11-09 | finding-lasting-record | FINE | NO EVIDENCE | c2-run.sh: "fix: exit 1 in 1s, first name not listed: bootstrap-consumer" on fix, nofix and pre, no case rows, NO FLIP |
| 2026-11-09 | keeper-stillborn-spawn | FINE | NO EVIDENCE | c2-run.sh: "fix: exit 1 in 1s, first name not listed: bootstrap-consumer" on fix, nofix and pre, no case rows, NO FLIP |
| 2026-11-09 | dispatch-holds-shared-defect | FINE | NO EVIDENCE | c2-run.sh: "fix: exit 1 in 2s, first name not listed: bootstrap-consumer" on fix, nofix and pre, no case rows, NO FLIP |
| 2026-11-11 | block-draft-guard | FINE | NO EVIDENCE | c2-run: all three runs exit 1, "first name not listed: bootstrap-consumer"; no case rows, runner NO FLIP |
| 2026-11-11 | hold-followups | FINE | NO EVIDENCE | c2-run: all three runs exit 1, "first name not listed: bootstrap-consumer"; no case rows, runner NO FLIP |
| 2026-11-11 | finding-routes-defect-grammar | FINE | NO EVIDENCE | c2-run: all three runs exit 1, "first name not listed: bootstrap-consumer"; no case rows, runner NO FLIP |
| 2026-11-12 | retired-respawn-prompt | FINE | NO EVIDENCE | c2-run: all three runs exit 1, "first name not listed: bootstrap-consumer"; no case rows, runner NO FLIP |
| 2026-11-12 | heartbeat-read-cheaper | FINE | NO EVIDENCE | c2-run: all three runs exit 1, "first name not listed: bootstrap-consumer"; no case rows, runner NO FLIP |
| 2026-11-12 | requirement-deleted-under-open-plans | FINE | NO EVIDENCE | c2-run: all three runs exit 1, "first name not listed: bootstrap-consumer"; no case rows, runner NO FLIP |
| 2026-11-14 | reserve-numbered-artefact | FINE | NO EVIDENCE | c2-run: runner NO TEST, no case rows (doc-only diff, no selftest case) |
| 2026-11-14 | finish-level-at-merge | FINE | NO EVIDENCE | c2-run: all three runs exit 1, "first name not listed: bootstrap-consumer"; no case rows, runner NO FLIP |
| 2026-11-14 | retest-renamed-branch-path | FINE | NO EVIDENCE | c2-run: all three runs exit 1, "first name not listed: bootstrap-consumer"; no case rows, runner NO FLIP |
| 2026-12-03 | k8s-background-setup | FINE | CONCERN | c2-run FLIP 6, but new case "session start returns before the stub finishes	PASS	PASS	new" names the Goal's return-at-once behaviour and reads PASS/PASS |
| 2026-12-03 | k8s-preload-images | FINE | NO EVIDENCE | c2-run: NO TEST, no case rows (README-only diff, code removed per measurement) |
| 2026-12-03 | catchup-bound-first-parent | FINE | NO EVIDENCE | c2-run: all three runs exit 1, "first name not listed: bootstrap-consumer"; no case rows, runner NO FLIP |
| 2026-12-04 | clerk-retired-plan-issue-sweep | FINE | NO EVIDENCE | c2-run: all three runs exit 1, "first name not listed: bootstrap-consumer"; no case rows, runner NO FLIP |
| 2026-12-04 | manager-abandon-owned-item | FINE | NO EVIDENCE | c2-run: all three runs exit 1, "first name not listed: bootstrap-consumer"; no case rows, runner NO FLIP |
| 2026-12-04 | role-start-repair-in-code | FINE | NO EVIDENCE | c2-run: all three runs exit 1, "first name not listed: bootstrap-consumer"; no case rows, runner NO FLIP |
| 2026-12-05 | audit-records-session-cost | FINE | FINE | - | 3.31 |
| 2026-12-05 | verifier-tree-fence | FINE | FINE | - | 1.52 |
| 2026-12-05 | manager-tree-state-step | FINE | N/A | - | 1.46 |
| 2026-12-06 | long-run-declared | FINE | FINE | - | 9.79 |
| 2026-12-06 | shard-double-worker | FINE | N/A | - | 2.19 |
| 2026-12-06 | finish-running-pid | FINE | FINE | - | 1.03 |
| 2026-12-09 | verifier-repass-owed | FINE | FINE | - | 1.63 |
| 2026-12-09 | orchestrator-retire-wording | FINE | CONCERN | c2 row: "orchestrator-reference.md § RETIRE spells `retire-reported=` goes, it is this session's own.	PASS	PASS	new" — the placement case the Acceptance names does not flip (runner FLIP 1 came from another row) | 1.29 |
| 2026-12-09 | retire-outcome-trailer-paragraph | FINE | CONCERN | c2 row: "11: an empty Outcome: trailer is not called stray	PASS	PASS	new" — case for review fix r1 reads PASS/PASS (cases 9 and 10 flip, FLIP 2) | 0.99 |
| 2026-12-21 | lineup-5-6 | FINE | NO EVIDENCE | C2 missing: `c2-run.sh` says `NO TEST`; C1 read from the workstream Goal and Review (`plan: fast`, no plan file) | 4.03 |
| 2026-12-22 | relayed-answer-release-text | FINE | FINE | - | 2.14 |
| 2026-12-22 | clerk-verdict-per-issue | FINE | FINE | - | 2.61 |
| 2026-12-22 | upstream-report-files-issue | FINE | FINE | - | 2.34 |
| 2026-12-23 | planned-skips-abandoned-branches | FINE | CONCERN | c2 row: "a stale clerk branch's plan is not PLANNED	PASS	PASS	new" — names the Goal's fix and reads PASS/PASS; its sibling "77 is absent" reads PASS/FAIL (FLIP 6) | 1.89 |
| 2026-12-23 | serves-read-no-pipe | FINE | FINE | - | 2.36 |
| 2026-12-23 | fast-lane-merge-ref | FINE | FINE | exempt c2 row: "a stale claim the base held and dropped binds no merge ref	PASS	PASS	new" — r1's defect was added by the branch (`git grep -cF -e 'merge ref'`: none at 1e768286, joharness.sh:2 at b5a5c742^) | 1.94 |
| 2026-12-24 | handover-node-not-a-file | FINE | FINE | - | 1.50 |
| 2026-12-24 | show-infile-text | FINE | FINE | - | 2.44 |
| 2026-12-24 | retired-ws-after-main-merge | FINE | FINE | - | 2.46 |
| 2026-12-30 | repass-reads-every-own-record | FINE | CONCERN | c2 row: "main's next record supersedes no record of the branch	PASS	PASS	new" — names the fix of r4 "main's retire and next record in one merge hid an edited inherited record's debt (fixed: `fb_added` filter, case added)" and reads PASS/PASS; plan calls that shape "Green today"; no text in the row or label shows it exempt (runner FLIP 19) | 13.49 |
| 2026-12-30 | branch-own-record-pick | FINE | CONCERN | c2 row: "a rename in two commits: the merge base is before the fix	PASS	PASS	new" — case for r12 "a rename done as copy then delete hides the fix (fixed: moved finding found by text, rn-copy case)" reads PASS/PASS; defect looks added by the branch, but no text in the row or label shows it exempt (runner FLIP 20) | 14.36 |
| 2026-12-30 | cloud-setup-steps | FINE | FINE | exempt c2 row: "a deleted list takes its failures with it	PASS	PASS	new" — r3's defect was added by the branch (`git grep -cF -e 'cloud-setup'`: none at 640d02a0, 14 at e92fc6b7^) | 4.48 |
