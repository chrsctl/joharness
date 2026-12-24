---
workstream: printf-grep-q-harness-scripts
status: in-progress
branch: printf-grep-q-harness-scripts
pr: none
plan: printf-grep-q-harness-scripts
issue: none
session: https://claude.ai/code/session_01J1YMK3NcMD8XQPEeuL5S8o
agent: sonnet
updated: 2026-12-24
next: verify, review, retire, PR, merge
---

## Goal

A match must never read as "not found" in the harness scripts either (plan
printf-grep-q-harness-scripts).

## Decisions

- A1: confirmed — `set -o pipefail; l=$(seq 1 100000); printf '%s\n' "$l" | grep -qxF 1; echo $?` printed 141 (2026-12-24).
- A2: confirmed — new finder over the origin/main files lists 1 site in handover-context.sh, 3 in handover-guard.sh and sites in the three topics only.
- Finder is a small shell reader in awk, not a wider regex: the listed shapes need quote and group state.
- Finder reports a file it cannot read to the end, so a derail is not a silent pass.

## Rejected

## Review

- r1: (verifier) spawn prompt carried more than plan stem, branch, base (fixed: re-pass prompt carries only those)
- r2: (verifier) one-line function bodies missed (fixed: planted case)
- r3: (verifier) printf out of, or grep into, a for/if/case/while compound missed (fixed: compound commands are frames, planted cases)
- r4: (verifier) `$( )` in an unquoted heredoc skipped (fixed: planted case)
- r5: (verifier) redirect before the command word hid it (fixed: planted cases)
- r6: (verifier) env/nice/timeout option arguments hid grep; xargs not listed, its grep reads files (fixed: planted cases)
- r7: (verifier) sudo before grep still missed (wontfix: no script here or in the plan's shapes uses it)
- r8: (verifier) a group's printf leaked past `&&` to the next line (fixed: fixture lines)
- r9: (verifier) quoted `-q` or `grep` missed (fixed: planted case)
- r10: (verifier) false "unread" on a quote in "${ }" and a delimiter with a blank (fixed: planted cases)
- r11: (verifier) `printf -v` flagged (fixed: fixture line)
- r12: (verifier) `printf x >f | grep -q` flagged (wontfix: errs loud, no real use)
- r13: (verifier) finder excluded its own file on a false reason (fixed: exclusion dropped)
- r14: (verifier) a planted case passed on an "unread" line (fixed: rejected)
- r15: (verifier) dead code in the end-of-line block (fixed)
- r16: (verifier) an empty file list or dead awk passed silently (fixed)
- r26: (verifier) pass over 6681ccce..2e0a525e: 5 findings (no change)
- r17: (verifier) re-pass: script text in a quoted heredoc or `-c` string no longer read (wontfix: data, not code of the file; no such site in the tree)
- r18: (verifier) re-pass: nothing failed without the gr_docs fix (fixed: finder counts gr_docs as a printer, planted case)
- r19: (verifier) re-pass: no case asserted the scan width (fixed: pgq_tree cases)
- r20: (verifier) re-pass: `((…) || …)` subshell, `exec -a`, spaced `--signal`/`-o` still missed (wontfix: not in the plan's shapes, no such site in the tree)
- r21: (verifier) re-pass: `a[1<<2]` reads unread and a grep on a here-string in a fed group is flagged (wontfix: errs loud)
- r22: a `[[ ]]` closed at the `]]` of a `[[:class:]]`, hiding a later site (fixed: planted cases)
- r23: backtick or split `$( )` in an unquoted heredoc missed (wontfix: no such site in the tree)
- r24: a grep on a named file inside a fed group is flagged (wontfix: errs loud)
- r25: `trap`/`eval` strings not read (fixed: header says so; reading them is wontfix, no such site)

## Blockers

None.

## Where to look

- `.agents/harness/selftest/printf-grep-q.sh:printf_grep_q_sites` — the finder.
