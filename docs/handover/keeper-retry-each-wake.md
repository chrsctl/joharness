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
next: Edit keeper.md, orchestrator-reference.md § Create session, orchestrator.md manager prompt; run ci and verify
---

## Goal

gx ran with no orchestrator from 04:56 to 13:58 UTC on 2026-12-06. Its keeper
met one auto-mode classifier denial on a SWAP `create_session` (2026-12-05
13:08) and skipped every start after it, about 24 wakes, without re-reading
keeper.md (it only hashed it). And `create_session` now refuses a prompt that
opens with `/`, so step 3's `prompt` = `/orchestrator` fails even when tried.

## Decisions

- A refusal binds the wake that met it only; each wake runs every step afresh.
- Spawn prompts open with words naming the command (`Run /orchestrator.`);
  role routing already reads "names", not "opens with".
- SWAP's ledger-carrying prompt stays: the ledger has no other home. Flagged
  to the human as the likely classifier trigger, not redesigned here.

## Rejected

- Shrinking the SWAP prompt to a bare command: drops the fleet's ledger.

## Review

## Blockers

None.

## Where to look

- `.claude/commands/keeper.md` — Tools, step 1, step 3, Register.
- `.agents/docs/orchestrator-reference.md` § Create session.
