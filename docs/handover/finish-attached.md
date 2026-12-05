---
workstream: finish-attached
status: in-progress
branch: claude/ecstatic-bohr-zzl782
pr: none
plan: fast
issue: none
session: https://claude.ai/code/session_01J1YMK44L3AsshwjeyqW8Xy
agent: haiku
updated: 2026-12-05
next: Route the pid leftover (issue), then open the PR
---

## Goal

A human, on the chrsctl/gx manager go-meta-oom-bound: "The finish run is not
attached to this session" — the second session to wait on a `finish` the
session did not own. Make the harness say how a long run is attached.

## Decisions

- Wording, not code: the rule already said "background command"; the
  manager read it as shell `&`. Name the tool's background task and the
  three detaching forms. A pid on finish's `running` line (so a stale
  output file is told from a live run) needs a selftest file too, past the
  fast lane's 3 paths: routed to #852.

## Review

- r1: edge review clean (no change)
- r2: (verifier) pid-on-running-line leftover unrouted before the PR (fixed: routed to #852, cited on the PR body line)
- r3: (verifier) mechanism claims unverified; Why lacks the WEAK tag of its neighbours (fixed: tagged WEAK; the setsid command line is quoted from the transcript)
- r4: (verifier) AGENTS.md bans detaching for every background command, the reference only for finish (no change: the broader ban is meant; ci and verify die the same way)
- r5: (verifier) timeout bound can exceed the tool's 2 h maximum (fixed: the cap and what happens at it are stated)
- r6: (verifier) progress line said to be on stderr, written to fd 8 (no change: joharness.sh cmd_finish does exec 8>&2)
- r7: (verifier) stale running line: rule gives no command to tell a live run (fixed: a ps command whose bracketed pattern never matches its own line)
- r8: (verifier) Monitor named by the tool, banned here (no change: banned only when sized to the run's length, as before)
- r9: (verifier) review recorded before ci, verify and verifier ran (fixed: ci pass, verify 6 passed 0 failed, verifier ran; findings here)
- r10: (verifier) Goal rests on a reading of the manager's intent (no change: the detached command is quoted verbatim from list_events)

## Blockers

None.

## Where to look

- `.agents/docs/manager-reference.md` § Waiting on finish — the rule and its why.
