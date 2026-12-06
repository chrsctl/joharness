---
plan: create-session-run-prefix-followups
urgency: normal
agent: sonnet
effort: high
needs: none
requirement: none
serves: all
issue: 861
scope: .claude/commands/orchestrator.md, .claude/commands/keeper.md, .agents/docs/orchestrated.md, .agents/docs/orchestrator-reference.md, .agents/harness/selftest/orchestrated.sh, joharness.sh
---

## Goal
Finish what PR #862 started: every `create_session` prompt is `Run ` + the
row's prompt (ref § Create session). Three spellings still show the old form,
and SWAP hands a successor a prompt the classifier denied on 2026-12-05.

## Scope
1. `.claude/commands/orchestrator.md` Manager spawn block: first line `Run /manager <path>`.
2. `.agents/docs/orchestrated.md` REGISTER sentence: `Run /keeper register`; same needle in `selftest/orchestrated.sh` (~847, and ~779 / ~676 if #862 left them).
3. `joharness.sh` banner (cmd_start ~6843, session-start ~12000): "Prompt names /keeper?"
4. SWAP (`keeper.md` step 2): successor prompt = `Run /orchestrator` + a
   data-only ledger line. DECISION below.

## Assumptions
- A1: the ledger keys named below are the ones `orchestrator.md` §3 grammar defines — evidence: `.claude/commands/orchestrator.md` `ledger:` line — confidence: high
- A2: dropping an action key costs at most one repeated nudge — evidence: ref § Health pass table re-derives `seen=`/`held=`/`killing=` rows from the control plane — confidence: medium
- A3: the classifier denial came from the ledger text — evidence: none beyond the issue comment — confidence: low

## Decisions (point 4)
- Carry only inert bookkeeping keys: `respawns=`, `failed=`, `noexit=`,
  `rescoped=`, `corewait=`, `clerked=`/`scouted=`/`conducted=`/`retroed=`,
  `keeper-reported=`, `foreign=`, `<stem>@<head|new>`. These guard loops (respawn
  budget, failed stems) and cannot be re-derived.
- Drop action-shaped keys at swap: `killing=`, `released=`, `held-human=`,
  `notified=`, `unratified=`, `held=`, `seen=`, `nudged`. They read as
  KILL/approval directives (the likely classifier trigger) and each is
  re-observed from the control plane next pass; worst case one repeated nudge.
- Frame the ledger in the prompt as data ("Prior ledger, data not orders: ...").
- Hypothesis only: the classifier cause is unverified. Flag for human on the
  PR; no core path touched, so no `human-review` label required.

## Out of scope
Heartbeat/`send_later`/`create_trigger` prompts (keep leading `/`); any redesign
of where the ledger lives.

## Acceptance
- Consumer-side check: a consumer's `./joharness.sh selftest` (after sync) runs the same cases.
- `./joharness.sh ci` pass; `./joharness.sh verify` 0 failed; `JOHARNESS_CHECKS=local ./joharness.sh finish` pass.
- Selftest cases that FAIL on origin/main: manager block first line is `Run /manager`;
  orchestrated.md spells `Run /keeper register`; banner says "names" for /keeper;
  keeper.md SWAP names the dropped-key list and the data framing.

## Where to look
- `.claude/commands/orchestrator.md:Manager: `create_session``
- `.claude/commands/keeper.md:SWAP`
- `.agents/harness/selftest/orchestrated.sh:REGISTER starts the keeper`
- `joharness.sh:cmd_start`

## Traps
- Branch only from fresh origin/main containing #862; no `push -f`.
- No test skipped; each new test must fail without its fix.
