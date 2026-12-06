---
plan: orchestrator-self-swap
urgency: normal
agent: opus
effort: high
needs: none
requirement: none
serves: all
issue: 866
scope: .claude/commands/keeper.md, .claude/commands/orchestrator.md, .agents/docs/orchestrator-reference.md, .agents/docs/orchestrated.md, .agents/harness/selftest/orchestrated.sh
---

## Goal

In a cloud consumer the auto-mode classifier denies both of the keeper's
cross-session calls: `set_session_title` on the live orchestrator (SWAP step
1) and `create_session` (step 3 and SWAP step 2). Measured on gx 2026-12-06;
a project `permissions.allow` rule did not help (#866 and its comment). So
the swap never happens. Move it into the orchestrator: on the pass that
would first arm `retire=yes`, it retitles ITSELF `💤 orchestrator (retired):
<owner/repo>` and starts its own successor with `create_session`, the call it
already makes for managers. The successor prompt is the one keeper.md SWAP
step 2 builds today. The keeper keeps only "no LIVE orchestrator → start
one" as a fallback.

## Scope

- `.agents/docs/orchestrator-reference.md` § RETIRE — rewritten as the
  self-swap: lineage guard, retitle self, `create_session` the successor
  (prompt built as SWAP step 2 did), Source check, rollback on refusal,
  report line. § 0. Start step 3: `(RUN END, SWAP)` becomes `(RUN END,
  RETIRE)`. The silent-keeper paragraph becomes the "retire stalled" notice.
- `.claude/commands/orchestrator.md` — §4 RETIRE paragraph and RUN END's
  "A retired title is final" sentence; Pass entry, Retired and Superseded
  wording that names the keeper's SWAP; §0 ledger source; the ledger key
  `keeper-reported=` renamed `retire-reported=`.
- `.claude/commands/keeper.md` — SWAP section removed; step 2's
  `retire=yes` branch becomes a plain LIVE report; step 3's "SWAP's report
  counts" goes; the doorbell paragraph runs steps 1 to 3 only.
- `.agents/docs/orchestrated.md` — the "Start each run fresh", "One spawner,
  one turn", "What the keeper copies", "Lineage stays flat" paragraphs
  restated for the self-swap.
- `.agents/harness/selftest/orchestrated.sh` — needles: retitle-before-spawn
  ordering checked in the reference, successor prompt rules, keeper no
  longer swaps, lineage guard, rollback.

## Assumptions

- A1: The orchestrator already holds `create_session`, `set_session_title`,
  `archive_session` and may retitle itself (RUN END) — evidence:
  `.claude/commands/orchestrator.md:## Tools`, `RUN END.` — confidence: high.
- A2: A `create_session` child sits one lineage level below its parent, so
  each self-swap deepens the chain by one; this session reads `lineage`
  depth 1, limit 8 — evidence: `.agents/docs/orchestrated.md:Lineage stays
  flat`, `get_session` on this session 2026-12-06 — confidence: high.
- A3: The successor's "## 0. Start" step 3 finds the old one not LIVE when it
  is retitled 💤 before `create_session` and holds no pending wake (the wake
  that woke this pass has fired; this pass arms none) — evidence:
  `.agents/docs/orchestrator-reference.md:A retired or duplicate title` —
  confidence: high.
- A4: Nothing outside the five scope files spells SWAP, `retire ready` or
  `keeper-reported` — evidence: `grep -rn 'SWAP\|retire ready\|keeper
  silent\|keeper-reported' --include=*.md --include=*.sh .` on origin/main
  — confidence: high.

## Out of scope

- Any core path (`.claude/settings.json`, `joharness.conf`, `.github`): no
  permission rule; #866 measured it does not help.
- Making the keeper's fallback `create_session` succeed under the
  classifier: the fallback may still be refused, as the issue says.
- `joharness.sh` dispatch output, `JOHARNESS_ORCHESTRATOR_PASSES` default.
- Changing how the successor runs "## 0. Start".

## Acceptance

- `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — `0 failed`.
- `grep -c 'SWAP' .claude/commands/keeper.md` — `0`.
- `bash .agents/harness/selftest.sh 2>&1 | grep -c 'self-swap'` — at least 1
  passing assertion; the selftest fails if the retitle line follows the
  `create_session` line in § RETIRE.

## Where to look

- `.claude/commands/keeper.md:SWAP` — the prompt build to move.
- `.agents/docs/orchestrator-reference.md:## RETIRE` — the section to rewrite.
- `.claude/commands/orchestrator.md:RETIRE.` — the pointer.
- `.agents/harness/selftest/orchestrated.sh:the keeper's swap retitles before it starts the successor` — ordering assertion to move.

## Traps

- No edit under `./joharness.sh protocol-paths`.
- Never skip, disable or quarantine a test to get green.
- Glossary spellings: `ci` fails on the others.
