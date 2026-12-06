---
workstream: keeper-retry-each-wake
status: in-progress
branch: claude/gracious-hopper-ch0tmr
pr: none
plan: fast
issue: none
session: https://claude.ai/code/session_01J1YMK61BLKr8DSwcBT4vps
agent: sonnet
updated: 2026-12-06
next: Run ci, verify and finish; open the PR; merge
---

## Goal

gx ran with no orchestrator from 04:56 to 13:58 UTC on 2026-12-06. Its keeper
met one auto-mode classifier denial on a SWAP `create_session` (2026-12-05
13:08) and skipped every start after it, about 24 wakes, without re-reading
keeper.md (it only hashed it). And `create_session` now refuses a prompt that
opens with `/`, so step 3's `prompt` = `/orchestrator` fails even when tried.

## Decisions

- A refusal binds the wake that met it only; each wake runs every step afresh.
- Spawn prompts open with words naming the command (`Run /orchestrator`);
  role routing already reads "names", not "opens with".
- SWAP's ledger-carrying prompt stays: the ledger has no other home. Flagged
  to the human as the likely classifier trigger, not redesigned here.

## Rejected

- Shrinking the SWAP prompt to a bare command: drops the fleet's ledger.

## Review

- r1: (verifier) orchestrated.sh:711 needle ended `never a copy you hold.`, which the step 1 rewording broke (fixed)
- r2: (verifier) orchestrator.md manager block still shows `/manager <path>` as the prompt's first line (wontfix: a 4th path breaks the fast lane; § Create session governs it, since that spawn says `as ref § Create session`; routed as #861)
- r3: (verifier) orchestrated.md:627 and its needle still say REGISTER starts the keeper with `/keeper register` (wontfix: true as the command it names; wording outside the lane, #861)
- r4: (verifier) fast lane is at its 3-path bound (no change: the diff holds 3)
- r5: (verifier) joharness.sh banner tests `Prompt is /keeper?` literally; `Run /keeper register` reaches keeper.md through the title guard only (wontfix: harness script outside the lane, #861)
- r6: (verifier) reference § Role sessions said the `--ordered` first line is `/retro --ordered` (fixed)
- r7: (verifier) "measured 2026-12-06" named no command (fixed)
- r8: (verifier) the needles check prose, not the keeper's behaviour (no change: a keeper wake is a control-plane turn no selftest can run)
- r9: (verifier) duplicate shellcheck directive; trailing period in the workstream Decision (fixed)
- r11: ci red: the SWAP order check greps step 2's old wording, `prompt` = that wake (fixed)
- r12: ci red: shellcheck SC2016, the inserted refutes took the directive from the REGISTER refute below them (fixed)
- r10: (verifier) "never retried in that wake" vs step 3's no-checkout respawn (no change: a respawn follows a session the call returned, not a refusal)

## Blockers

None.

## Where to look

- `.claude/commands/keeper.md` — Tools, step 1, step 3, Register.
- `.agents/docs/orchestrator-reference.md` § Create session.
