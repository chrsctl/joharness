# joharness.sh role — one selftest topic, sourced by ../selftest.sh in the
# order that file lists.
#
# Not runnable alone and not meant to be: the runner defines the assertion
# helpers, the counters and the shared fixtures, and sourcing is inlining.
#
# The periodic roles' prelude as one command (plan role-prelude-command):
# authority, the pruned fetch, the role's own report and its plain exits,
# the branch under the role's name, the claim file where the role writes
# one, the twin check, the retire. Every case reads the LAST line — `GO
# <branch>` or `STOP: <reason>` — and, where the command pushed, the
# fixture's own bare origin: a claim that only exists locally is no claim.
#
# Fixture names carry a `role_` prefix: topics share one shell.
#
# shellcheck shell=bash disable=SC2154

step "joharness.sh role"

role_work="${TMP}/rolework"
role_twin="${TMP}/roletwin"
role_origin="${TMP}/roleorigin.git"
# One day for the script under test and the assertions, or a run that crosses
# UTC midnight reds (issue 955): `date` with a %Y format answers the day this
# topic started, from noon on, so the time of day advances and never wraps.
role_path="$PATH"
role_date="$(command -v date)"
role_start="$("$role_date" +%s)"
role_pin=$((role_start - role_start % 86400))
role_at="-d \"@\$t\""
"$role_date" -d @0 +%s >/dev/null 2>&1 || role_at="-r \"\$t\""
mkdir -p "${TMP}/rolepin"
cat >"${TMP}/rolepin/date" <<PIN
#!/bin/sh
for a; do case "\$a" in -[dfr]*|-[!-]*[dfr]*|--date*|--file*|--reference*) exec "$role_date" "\$@" ;; esac; done
for a; do case "\$a" in +*%Y*)
  t=\$(( $role_pin + 43200 + \$("$role_date" +%s) - $role_start ))
  exec "$role_date" $role_at "\$@" ;;
esac; done
exec "$role_date" "\$@"
PIN
chmod +x "${TMP}/rolepin/date"
PATH="${TMP}/rolepin:${PATH}"
role_today="$(date -u +%Y-%m-%d)"
git init -q --bare "$role_origin"
git init -q "$role_work"
git -C "$role_work" symbolic-ref HEAD refs/heads/main
mkdir -p "${role_work}/docs/handover" "${role_work}/docs/plans" "${role_work}/docs/product" \
  "${role_work}/.agents/harness" "${role_work}/.agents/env/none" \
  "${role_work}/.agents/docs/handover" "${role_work}/.claude/commands"
cp "${ROOT}/joharness.sh" "${role_work}/joharness.sh"
cp "${ROOT}/.agents/harness/queue-context.sh" \
   "${ROOT}/.agents/harness/handover-context.sh" "${role_work}/.agents/harness/"
cp "${ROOT}/.agents/docs/handover/TEMPLATE.md" "${role_work}/.agents/docs/handover/"
for role_c in clerk scout retro-audit retro; do
  printf '# %s\n' "$role_c" >"${role_work}/.claude/commands/${role_c}.md"
done
printf '# none\n' >"${role_work}/.agents/env/none/AGENTS.md"
printf 'JOHARNESS_ENV=none\n' >"${role_work}/joharness.conf"
commit_all "$role_work" "base"
git -C "$role_work" remote add origin "$role_origin"
git -C "$role_work" push -qu origin main
git clone -q "$role_origin" "$role_twin"

# <args...> — the command in the work clone; rc on the last line.
role_run() {
  ( cd "$role_work" && env JOHARNESS_CONF="${role_work}/joharness.conf" \
      JOHARNESS_SCOUT_REVIEWER=rev "$@" 2>&1; printf 'rc=%s\n' "$?" )
}
role_last() { printf '%s\n' "$1" | grep -E '^(GO |STOP: )' | tail -1; }
role_on_origin() { git -C "$role_origin" cat-file -e "$1" 2>/dev/null; }
# The pin itself, or a run that stays inside one day proves nothing about it.
expect "the script under test reads the pinned day, from noon" "${TMP}/rolepin/date ${role_today}T12" \
  "$(role_run sh -c "echo \"\$(command -v date) \$(date -u +%Y-%m-%dT%H)\"")"

# --- authority not VERIFIABLE: nothing else runs ------------------------------
out="$(role_run env HANDOVER_BASE_BRANCH=nope ./joharness.sh role scout --session s --agent sonnet)"
expect "authority UNVERIFIED stops the prelude" "STOP: authority UNVERIFIED" "$(role_last "$out")"
expect "a STOP exits 1" "rc=1" "$out"
refute "and nothing is fetched or cut" "branch    :" "$out"

# --- a stale origin/main ref: the prelude fetches it before authority ----------
# A container can start on current main with a remote ref left from an older
# clone: every rule merged since then read as drift, and the clerk and retro
# stopped NOT VERIFIABLE on a clean checkout (gx, 2026-11-16). The fetch moves
# the remote ref only; a rule edited in the checkout still stops the prelude.
role_so="${TMP}/rolestaleorigin.git"
role_sw="${TMP}/rolestalework"
role_sp="${TMP}/rolestalepush"
git clone -q --bare "$role_origin" "$role_so"
git clone -q -b main "$role_so" "$role_sw"
role_old="$(git -C "$role_sw" rev-parse HEAD)"
git clone -q -b main "$role_so" "$role_sp"
printf '# clerk, reviewed and merged\n' >"${role_sp}/.claude/commands/clerk.md"
commit_all "$role_sp" "a rule change, merged"
git -C "$role_sp" push -q origin main
git -C "$role_sw" pull -q --ff-only origin main
git -C "$role_sw" update-ref refs/remotes/origin/main "$role_old"
role_stale() {
  ( cd "$role_sw" && env JOHARNESS_CONF="${role_sw}/joharness.conf" "$@" 2>&1; printf 'rc=%s\n' "$?" )
}
out="$(role_stale ./joharness.sh role clerk --ordered)"
refute "a stale origin/main ref is fetched, not read as drift" "STOP: authority" "$out"
expect "and authority passes" "authority : VERIFIABLE" "$out"
git -C "$role_sw" checkout -q main
git -C "$role_sw" reset -q --hard origin/main
printf '# clerk, edited here\n' >"${role_sw}/.claude/commands/clerk.md"
out="$(role_stale ./joharness.sh role clerk --ordered)"
expect "a rule edited in the checkout still stops the prelude" \
  "STOP: authority NOT VERIFIABLE" "$(role_last "$out")"

# --- a shallow clone, fresh ref: the prelude unshallows before the cycle read
# A copy of the origin with 60 more commits, so --depth 50 really cuts.
role_do="${TMP}/roledeeporigin.git"
role_dp="${TMP}/roledeeppush"
role_dw="${TMP}/roleshallowwork"
git clone -q --bare "$role_origin" "$role_do"
git clone -q -b main "$role_do" "$role_dp"
for role_i in $(seq 1 60); do
  git -C "$role_dp" -c user.name=t -c user.email=t@t commit -q --allow-empty -m "c${role_i}"
done
git -C "$role_dp" push -q origin main
if git clone -q --depth 50 -b main "file://${role_do}" "$role_dw" 2>/dev/null &&
   [ "$(git -C "$role_dw" rev-parse --is-shallow-repository)" = true ]; then
  out="$( cd "$role_dw" && env JOHARNESS_CONF="${role_dw}/joharness.conf" ./joharness.sh role clerk --ordered 2>&1 )"
  expect "a --depth 50 clone: role clerk ends GO" "GO " "$(role_last "$out")"
  refute "and not on a shallow STOP" "shallow clone" "$out"
else
  skip "role on a shallow clone" "file:// shallow clone unavailable here"
fi

# --- audit not due: its plain exit (role conduct is the alias) ----------------
out="$(role_run ./joharness.sh role conduct)"
expect "conduct not due stops" "STOP: cadence   : not due" "$(role_last "$out")"
refute "and cuts no branch" "branch    :" "$out"
out_audit="$(role_run ./joharness.sh role retro --audit)"
expect "retro --audit not due stops" "STOP: cadence   : not due" "$(role_last "$out_audit")"
refute "retro --audit not due cuts no branch" "branch    :" "$out_audit"
expect "retro --audit prints its own header" "== role retro --audit (" "$out_audit"
if [ -n "$(role_last "$out")" ] && [ "$(role_last "$out")" = "$(role_last "$out_audit")" ]; then
  pass "role conduct and role retro --audit print the same last line"
else
  fail "role conduct and role retro --audit print the same last line"
fi
expect "retro --audit --retire: no claim file" "STOP: retro --audit writes no claim file: nothing to retire" \
  "$(role_last "$(role_run ./joharness.sh role retro --audit --retire)")"

# --- retro not due: its plain exit, as audit's -----------------------------
out="$(role_run ./joharness.sh role retro)"
expect "retro not due stops" "STOP: retro : not due" "$(role_last "$out")"
refute "retro not due cuts no branch" "branch    :" "$out"
expect "retro --retire: no claim file" "STOP: retro writes no claim file" \
  "$(role_last "$(role_run ./joharness.sh role retro --retire)")"

# --- --ordered: the clock skipped, nothing else (plan role-on-demand) --------
# Nothing to review yet: an ordered pass still stops, naming the empty sample.
out="$(role_run ./joharness.sh role retro --ordered)"
expect "retro --ordered with an empty sample stops on it" \
  "STOP: sample    : none — every session that blocked" "$(role_last "$out")"
refute "and never on the clock" "STOP: retro : not due" "$(role_last "$out")"
refute "and cuts no branch" "branch    :" "$out"
out="$(role_run ./joharness.sh role retro --audit --ordered)"
expect "retro --audit --ordered with an empty sample stops on it" \
  "STOP: sample    : none — no manager workstream file" "$(role_last "$out")"
# The clerk's clock off is no hole in the reviewers' exits.
out="$(role_run env JOHARNESS_CLERK_HOURS=0 ./joharness.sh role retro --ordered)"
expect "the clerk off: retro --ordered still stops on the empty sample" \
  "STOP: sample    : none" "$(role_last "$out")"
out="$(role_run env JOHARNESS_CLERK_HOURS=0 ./joharness.sh role retro --audit)"
expect "the clerk off: retro --audit still stops not due" \
  "STOP: cadence   : not due" "$(role_last "$out")"
out="$(role_run ./joharness.sh role scout --ordered --session s --agent sonnet)"
expect "scout --ordered stops: scout has no clock" \
  "STOP: scout has no clock: --ordered is for clerk and retro" "$(role_last "$out")"
refute "and runs no prelude" "authority :" "$out"

# Both ledgers landed an hour ago; then one blocked session (trace's sample)
# and one retired manager file (audit's), both after it: not due, work waiting.
role_hour_ago="$(( $(date +%s) - 3600 ))"
printf '| date | branch | session | outcome |\n|------|--------|---------|---------|\n' \
  >"${role_work}/docs/retro-log.md"
# One audit CONCERN, untraced: trace's other work.
printf '| date | stem | C1 | C2 | note |\n|------|------|----|----|------|\n| %s | role-concern | CONCERN | - | |\n' \
  "$role_today" >"${role_work}/docs/conduct-log.md"
git -C "$role_work" add -A
GIT_COMMITTER_DATE="@${role_hour_ago}" GIT_AUTHOR_DATE="@${role_hour_ago}" \
  git -C "$role_work" commit -qm "both ledgers land"
printf -- '---\nworkstream: role-done\nstatus: done\nbranch: m/role-done\nplan: none\nagent: sonnet\n---\n\n## Goal\nFixture.\n' \
  >"${role_work}/docs/handover/role-done.md"
commit_all "$role_work" "role-done claimed"
git -C "$role_work" rm -q docs/handover/role-done.md
commit_all "$role_work" "role-done retired"
git -C "$role_work" push -q origin main
out="$(role_run ./joharness.sh role retro --ordered)"
expect "retro --ordered, no failed session but an untraced CONCERN: GO" \
  "GO retro-${role_today}-" "$(role_last "$out")"
expect "and the sample was empty" "sample    : none" "$out"
git -C "$role_work" checkout -q main
git -C "$role_work" branch -q -D "$(printf '%s\n' "$(role_last "$out")" | sed 's/^GO //')"
git -C "$role_work" checkout -qb m/role-blocked main
# The retire above emptied docs/handover/, and checkout took it.
mkdir -p "${role_work}/docs/handover"
printf -- '---\nworkstream: role-blocked\nstatus: blocked\nbranch: m/role-blocked\nplan: role-blocked\nsession: https://claude.ai/code/session_RoleBlocked1\nagent: sonnet\nnext: product: which way?\n---\n\n## Goal\nFixture.\n\n## Blockers\n\nNone.\n' \
  >"${role_work}/docs/handover/role-blocked.md"
commit_all "$role_work" "role-blocked blocks"
git -C "$role_work" push -q -u origin m/role-blocked
git -C "$role_work" checkout -q main

out="$(role_run ./joharness.sh role retro)"
expect "unordered, work waiting: retro still stops not due" "STOP: retro : not due" "$(role_last "$out")"
out="$(role_run env JOHARNESS_MAX_MANAGERS=0 ./joharness.sh role retro --ordered)"
expect "retro --ordered under the human's pause stops held" \
  "STOP: held — JOHARNESS_MAX_MANAGERS=0 is the human's pause" "$(role_last "$out")"
out="$(role_run env JOHARNESS_MAX_MANAGERS=0 ./joharness.sh role retro --audit --ordered)"
expect "retro --audit --ordered under the human's pause stops held" \
  "STOP: held — JOHARNESS_MAX_MANAGERS=0 is the human's pause" "$(role_last "$out")"
# Off is the human's switch: an ordered pass stops on it, work waiting or not.
expect "retro --ordered with the clock off stops on off" "STOP: retro : off" \
  "$(role_last "$(role_run env JOHARNESS_RETRO_HOURS=0 ./joharness.sh role retro --ordered)")"
expect "retro --audit --ordered with the clock off stops on off" "STOP: cadence   : off" \
  "$(role_last "$(role_run env JOHARNESS_CONDUCT_HOURS=0 ./joharness.sh role retro --audit --ordered)")"
# A bare pass started by hand meets the pause too, once its clock is due.
out="$(role_run env JOHARNESS_MAX_MANAGERS=0 JOHARNESS_RETRO_HOURS=1 ./joharness.sh role retro)"
expect "retro, due, under the human's pause stops held" \
  "STOP: held — JOHARNESS_MAX_MANAGERS=0 is the human's pause" "$(role_last "$out")"
out="$(role_run env JOHARNESS_MAX_MANAGERS=0 JOHARNESS_CONDUCT_HOURS=1 ./joharness.sh role retro --audit)"
expect "retro --audit, due, under the human's pause stops held" \
  "STOP: held — JOHARNESS_MAX_MANAGERS=0 is the human's pause" "$(role_last "$out")"
out="$(role_run ./joharness.sh role retro --ordered)"
expect "retro --ordered, not due, a sample: GO on its reviewer branch" \
  "GO retro-${role_today}-" "$(role_last "$out")"
expect "and the report still says not due" "retro : not due" "$out"
git -C "$role_work" checkout -q main
git -C "$role_work" branch -q -D "$(printf '%s\n' "$(role_last "$out")" | sed 's/^GO //')"
out="$(role_run ./joharness.sh role retro --audit)"
expect "unordered, work waiting: retro --audit still stops not due" \
  "STOP: cadence   : not due" "$(role_last "$out")"
out="$(role_run ./joharness.sh role retro --audit --ordered)"
expect "retro --audit --ordered, not due, a sample: GO on its reviewer branch" \
  "GO retro-audit-${role_today}-" "$(role_last "$out")"
git -C "$role_work" checkout -q main
git -C "$role_work" branch -q -D "$(printf '%s\n' "$(role_last "$out")" | sed 's/^GO //')"

# An audit in flight holds trace, ordered or not: dispatch's `suppressed`.
git -C "$role_work" checkout -qb "retro-audit-${role_today}-0002" main
printf 'x\n' >"${role_work}/role-audit-flight.txt"
commit_all "$role_work" "audit rows"
git -C "$role_work" push -q -u origin "retro-audit-${role_today}-0002"
git -C "$role_work" checkout -q main
out="$(role_run ./joharness.sh role retro --ordered)"
expect "retro --ordered with an audit in flight stops suppressed" \
  "STOP: suppressed — a clerk or an audit goes first: retro-audit-${role_today}-0002 in flight" "$(role_last "$out")"
out="$(role_run env JOHARNESS_RETRO_HOURS=1 ./joharness.sh role retro)"
expect "a due bare retro with an audit in flight stops suppressed" \
  "STOP: suppressed — a clerk or an audit goes first" "$(role_last "$out")"
git -C "$role_work" push -q origin --delete "retro-audit-${role_today}-0002"
git -C "$role_work" branch -q -D "retro-audit-${role_today}-0002"

# In flight: an ordered pass never makes two of one role.
git -C "$role_work" checkout -qb "retro-${role_today}-0001" main
printf 'x\n' >"${role_work}/role-retro-flight.txt"
commit_all "$role_work" "ledger rows"
git -C "$role_work" push -q -u origin "retro-${role_today}-0001"
git -C "$role_work" checkout -q main
out="$(role_run ./joharness.sh role retro --ordered)"
expect "retro --ordered with a reviewer in flight stops on IN FLIGHT" \
  "STOP: retro : IN FLIGHT" "$(role_last "$out")"
refute "and cuts no branch" "branch    :" "$out"

# Its twin check: the one row, Clock not due, the ledger unchanged = GO.
git -C "$role_work" checkout -q "retro-${role_today}-0001"
out="$(role_run ./joharness.sh role retro --twin)"
expect "unordered, a not-due Clock defers the twin" "STOP: TWIN Clock: not-due" "$(role_last "$out")"
out="$(role_run ./joharness.sh role retro --twin --ordered)"
expect "ordered, the one row and the ledger as cut: GO" "GO retro-${role_today}-0001" "$(role_last "$out")"
# Another reviewer's rows land on main: the ordered twin defers.
git -C "$role_twin" fetch -q origin
git -C "$role_twin" checkout -q -B main origin/main
printf '| %s | m/x | https://claude.ai/code/session_Other1 | nothing |\n' "$role_today" \
  >>"${role_twin}/docs/retro-log.md"
commit_all "$role_twin" "another reviewer's rows"
git -C "$role_twin" push -q origin main
out="$(role_run ./joharness.sh role retro --twin --ordered)"
expect "ordered, another reviewer's rows landed: TWIN deferred" \
  "STOP: TWIN ordered, but docs/retro-log.md changed on main since this branch was cut" "$(role_last "$out")"
git -C "$role_work" checkout -q main
git -C "$role_work" pull -q --ff-only origin main
git -C "$role_work" push -q origin --delete "retro-${role_today}-0001"
git -C "$role_work" branch -q -D "retro-${role_today}-0001"

# --- curate: the session role was removed -----------------------------------
out="$(role_run ./joharness.sh role curate --session s --agent sonnet)"
expect "role curate stops: the role was removed" \
  "STOP: the curator role was removed; run ./joharness.sh curate" "$(role_last "$out")"
expect "and exits 0" "rc=0" "$out"

# --- scout with no brief: off, a plain exit, nothing claimed -----------------
# scout.md's §0.3 reads no brief as `off`; the plan's `NO BRIEF` claim-and-
# retire exit is not in that text, and the text wins.
out="$(role_run ./joharness.sh role scout --session s --agent sonnet)"
expect "scout with no brief stops on off" \
  "STOP: scout     : off — no docs/product/SCOUT.md on main" "$(role_last "$out")"
if role_on_origin "refs/heads/scout-${role_today}"; then
  fail "no brief pushes no claim branch"
else
  pass "no brief pushes no claim branch"
fi

printf '# brief\n' >"${role_work}/docs/product/SCOUT.md"
commit_all "$role_work" "the brief"
git -C "$role_work" push -q origin main

# --- scout: flags required ---------------------------------------------------
out="$(role_run ./joharness.sh role scout)"
expect "scout without --session/--agent stops" \
  "STOP: --session and --agent are required for scout" "$(role_last "$out")"

# --- clean scout: claimed, pushed, GO -----------------------------------------
out="$(role_run ./joharness.sh role scout --session https://example.invalid/s1 --agent sonnet)"
expect "a clean scout reads GO on its dated branch" "GO scout-${role_today}" "$(role_last "$out")"
expect "GO exits 0" "rc=0" "$out"
role_claim="$(git -C "$role_origin" show "refs/heads/scout-${role_today}:docs/handover/scout-${role_today}.md" 2>/dev/null)"
expect "the claim file is on origin, named for the cycle" "workstream: scout-${role_today}" "$role_claim"
expect "its session from --session" "session: https://example.invalid/s1" "$role_claim"
expect "its agent from --agent" "agent: sonnet" "$role_claim"
expect "plan: none" "plan: none" "$role_claim"
refute "the template's comment is not copied" "<!--" "$role_claim"

# --- resumed on its own branch: no report consulted --------------------------
out="$(role_run env JOHARNESS_SCOUT_REVIEWER= ./joharness.sh role scout)"
expect "a scout resumed on its own branch reads GO resumed, even with the cycle off" \
  "GO scout-${role_today} (resumed)" "$(role_last "$out")"
refute "and consults no report" "scout     :" "$out"

# --- --retire ----------------------------------------------------------------
out="$(role_run ./joharness.sh role scout --retire)"
expect "--retire reads GO retired" "GO scout-${role_today} (retired)" "$(role_last "$out")"
if role_on_origin "refs/heads/scout-${role_today}:docs/handover/scout-${role_today}.md"; then
  fail "--retire deletes the claim file on origin"
else
  pass "--retire deletes the claim file on origin"
fi
expect "--retire on clerk: nothing to retire" "STOP: clerk writes no claim file" \
  "$(role_last "$(role_run ./joharness.sh role clerk --retire)")"

# --- a twin: STOP, retired first ---------------------------------------------
git -C "$role_work" checkout -q main
out="$(role_run ./joharness.sh role scout --session s2 --agent sonnet)"
expect "a taken name gets the -b suffix, never a force push" "GO scout-${role_today}-b" "$(role_last "$out")"
git -C "$role_twin" fetch -q origin
git -C "$role_twin" checkout -qb scout-twin origin/main
mkdir -p "${role_twin}/docs/handover"
printf -- '---\nworkstream: scout-%s\nstatus: in-progress\nbranch: scout-twin\nplan: none\n---\n' \
  "$role_today" >"${role_twin}/docs/handover/scout-${role_today}.md"
commit_all "$role_twin" "twin claim"
git -C "$role_twin" push -q origin scout-twin
out="$(role_run ./joharness.sh role scout --twin)"
expect "a twin in flight stops the scout" "STOP: TWIN scout-twin" "$(role_last "$out")"
if role_on_origin "refs/heads/scout-${role_today}-b:docs/handover/scout-${role_today}.md"; then
  fail "the deferring scout's claim is retired on origin"
else
  pass "the deferring scout's claim is retired on origin"
fi

# --- the start's shared exit: another branch in flight ----------------------
git -C "$role_work" checkout -q main
out="$(role_run ./joharness.sh role scout --session s3 --agent sonnet)"
expect "a scout in flight on another branch stops the start" \
  "STOP: scout     : IN FLIGHT" "$(role_last "$out")"
refute "and cuts no branch" "branch    :" "$out"

# --- a claim that never reached origin resumes nothing -----------------------
git -C "$role_work" checkout -qb scout-local main
mkdir -p "${role_work}/docs/handover"
printf -- '---\nworkstream: scout-%s\nstatus: in-progress\n---\n' "$role_today" \
  >"${role_work}/docs/handover/scout-${role_today}.md"
commit_all "$role_work" "an unpushed claim"
out="$(role_run ./joharness.sh role scout)"
refute "an unpushed claim is not a resume" "(resumed)" "$out"
expect "it runs the start instead" "STOP: --session and --agent are required for scout" \
  "$(role_last "$out")"

# --- a twin whose retire push is refused: the last line says so ---------------
git -C "$role_work" checkout -q main
git -C "$role_twin" push -q origin --delete scout-twin
cat >"${role_origin}/hooks/pre-receive" <<'HOOK'
#!/bin/sh
# Creations pass; any later update of a scout-…-c branch is refused.
while read -r old new ref; do
  case "$ref" in refs/heads/scout-*-c)
    [ "$old" = 0000000000000000000000000000000000000000 ] || exit 1 ;;
  esac
done
HOOK
chmod +x "${role_origin}/hooks/pre-receive"
out="$(role_run ./joharness.sh role scout --session s4 --agent sonnet)"
expect "a free name taken on origin only gets the next suffix" "GO scout-${role_today}-c" "$(role_last "$out")"
git -C "$role_twin" push -q origin scout-twin
out="$(role_run ./joharness.sh role scout --twin)"
expect "a refused retire is the last line, never hidden under TWIN" \
  "STOP: TWIN scout-twin, and the retire FAILED" "$(role_last "$out")"
if role_on_origin "refs/heads/scout-${role_today}-c:docs/handover/scout-${role_today}.md"; then
  pass "and the claim does still stand on origin"
else
  fail "and the claim does still stand on origin"
fi
rm -f "${role_origin}/hooks/pre-receive"

# --- conduct --twin: its one row, but the Clock is not due -------------------
git -C "$role_work" checkout -qb "conduct-${role_today}-0000" main
printf 'x\n' >"${role_work}/role-conduct.txt"
commit_all "$role_work" "ledger rows"
git -C "$role_work" push -q -u origin "conduct-${role_today}-0000"
expect "conduct --twin stops when the Clock no longer reads due" "STOP: TWIN Clock: not-due" \
  "$(role_last "$(role_run ./joharness.sh role conduct --twin)")"
# One reviewer branch at a time, or the twin sees the other as its sibling.
git -C "$role_work" checkout -q main
git -C "$role_work" push -q origin --delete "conduct-${role_today}-0000"
git -C "$role_work" branch -q -D "conduct-${role_today}-0000"
git -C "$role_work" checkout -qb "retro-audit-${role_today}-0000" main
printf 'x\n' >"${role_work}/role-retro-audit.txt"
commit_all "$role_work" "ledger rows"
git -C "$role_work" push -q -u origin "retro-audit-${role_today}-0000"
expect "retro --audit --twin stops when the Clock no longer reads due" "STOP: TWIN Clock: not-due" \
  "$(role_last "$(role_run ./joharness.sh role retro --audit --twin)")"

# --- clerk: a pass's name is its own (issue 907) ------------------------------
role_uo="${TMP}/roleuniqueorigin.git"
git clone -q --bare "$role_origin" "$role_uo"
git clone -q -b main "$role_uo" "${TMP}/roleuniquea"
git clone -q -b main "$role_uo" "${TMP}/roleuniqueb"
# <a|b> <args...> — the command in that clone.
role_u() {
  local d="${TMP}/roleunique$1"
  shift
  ( cd "$d" && env JOHARNESS_CONF="${d}/joharness.conf" ./joharness.sh "$@" 2>&1 )
}
role_un() { local l; l="$(role_last "$(role_u "$1" role clerk --ordered)")"; printf '%s' "${l#GO }"; }
role_na="$(role_un a)"
role_nb="$(role_un b)"
if [ -n "$role_na" ] && [ -n "$role_nb" ] && [ "$role_na" != "$role_nb" ]; then
  pass "two clones, neither pushed: the two clerk names differ"
else
  fail "two clones, neither pushed: the two clerk names differ (${role_na} / ${role_nb})"
fi
# The shape, so a suffix lost is red even across a second boundary.
if [[ "$role_na" =~ ^clerk-${role_today}-[0-9]{6}-[0-9]+$ ]]; then
  pass "a clerk name is date, time and digits"
else
  fail "a clerk name is date, time and digits (${role_na})"
fi
# The later cut pushes first: both read GO, and only a second --twin catches it.
for role_i in a b; do git -C "${TMP}/roleunique${role_i}" checkout -q main; done
role_na="$(role_un a)"
sleep 1
role_nb="$(role_un b)"
for role_i in a b; do
  mkdir -p "${TMP}/roleunique${role_i}/docs/plans"
  printf -- '---\nplan: role-u%s\n---\n' "$role_i" >"${TMP}/roleunique${role_i}/docs/plans/role-u${role_i}.md"
  commit_all "${TMP}/roleunique${role_i}" "plan ${role_i}"
done
git -C "${TMP}/roleuniqueb" push -q -u origin "$role_nb"
expect "the later cut, pushed first, reads GO" "GO ${role_nb}" "$(role_last "$(role_u b role clerk --twin)")"
git -C "${TMP}/roleuniquea" push -q -u origin "$role_na"
expect "the earlier cut, pushed second, reads GO" "GO ${role_na}" "$(role_last "$(role_u a role clerk --twin)")"
expect "--twin again on the later cut stops it" "STOP: TWIN ${role_na}" \
  "$(role_last "$(role_u b role clerk --twin)")"

# The rules that bound the second --twin and the duplicate drop live in prose.
role_cmd="$(tr '\n' ' ' <"${ROOT}/.claude/commands/clerk.md")"
expect "clerk.md bounds the --twin re-run to before the pull request" \
  "Never once your pull request is open" "$role_cmd"
expect "clerk.md fetches the base before the duplicate drop" \
  "Before opening it: \`git fetch origin main\`; merge it if HEAD lacks it" "$role_cmd"
expect "clerk.md keeps the other issues of a dropped plan" \
  "its other issues (with their \`## Issue remainder\` lines) added to that plan's" "$role_cmd"
expect "clerk.md takes the no-plan route only on an empty diff" \
  "an empty diff = the no-plan route, closing your pull request if open" "$role_cmd"

# --- clerk: GO alone, then the name tiebreak ---------------------------------
git -C "$role_work" checkout -q main
out="$(role_run ./joharness.sh role clerk --ordered)"
expect "clerk --ordered when not due: GO, as without it" "GO clerk-${role_today}" "$(role_last "$out")"
expect "and its report did read not due" "cadence   : not due" "$out"
role_cn="$(role_last "$out")"
git -C "$role_work" checkout -q main
git -C "$role_work" branch -q -D "${role_cn#GO }"
out="$(role_run ./joharness.sh role clerk)"
expect "a clerk cuts its dated branch and pushes nothing" "GO clerk-${role_today}-" "$(role_last "$out")"
role_cn="$(role_last "$out")"
role_cn="${role_cn#GO }"
if role_on_origin "refs/heads/${role_cn}"; then
  fail "the clerk claims by its first content push, not the command's"
else
  pass "the clerk claims by its first content push, not the command's"
fi
printf -- '---\nplan: role-fixture\n---\n' >"${role_work}/docs/plans/role-fixture.md"
commit_all "$role_work" "a plan"
git -C "$role_work" push -q -u origin "${role_cn}"
expect "the one clerk in flight reads GO on --twin" "GO ${role_cn}" \
  "$(role_last "$(role_run ./joharness.sh role clerk --twin)")"
# A clerk in flight holds audit, ordered or not: dispatch's `suppressed`.
git -C "$role_work" push -q origin --delete "retro-audit-${role_today}-0000"
expect "retro --audit --ordered with a clerk in flight stops suppressed" \
  "STOP: suppressed — a clerk goes first: ${role_cn} in flight" \
  "$(role_last "$(role_run ./joharness.sh role retro --audit --ordered)")"
git -C "$role_twin" fetch -q origin
git -C "$role_twin" checkout -qb "clerk-${role_today}-z" origin/main
mkdir -p "${role_twin}/docs/plans"
printf -- '---\nplan: role-later\n---\n' >"${role_twin}/docs/plans/role-later.md"
commit_all "$role_twin" "later sibling plan"
git -C "$role_twin" push -q origin "clerk-${role_today}-z"
expect "a sibling sorting after it leaves the clerk GO" "GO ${role_cn}" \
  "$(role_last "$(role_run ./joharness.sh role clerk --twin)")"
git -C "$role_twin" checkout -qb clerk-1999-01-01 origin/main
mkdir -p "${role_twin}/docs/plans"
printf -- '---\nplan: role-sibling\n---\n' >"${role_twin}/docs/plans/role-sibling.md"
commit_all "$role_twin" "sibling plan"
git -C "$role_twin" push -q origin clerk-1999-01-01
# The end push refused first: the pass is still in flight, and says FAILED.
printf '#!/bin/sh\nexit 1\n' >"${role_origin}/hooks/pre-receive"
chmod +x "${role_origin}/hooks/pre-receive"
out="$(role_run ./joharness.sh role clerk --twin)"
expect "a refused end push says FAILED" \
  "STOP: TWIN clerk-1999-01-01, and the end FAILED: ${role_cn} still reads in flight on origin" \
  "$(role_last "$out")"
rm -f "${role_origin}/hooks/pre-receive"
role_local="$(git -C "$role_work" rev-parse HEAD)"
printf 'draft\n' >"${role_work}/docs/plans/role-draft.md"
out="$(role_run ./joharness.sh role clerk --twin)"
expect "a same-cycle sibling sorting first stops the clerk" "STOP: TWIN clerk-1999-01-01" \
  "$(role_last "$out")"
expect "and names the commit it pushed" \
  "pushed    : $(git -C "$role_origin" rev-parse "${role_cn}") ends this pass on ${role_cn}" "$out"
expect "the pushed tip carries the trailer" "Clerk-End: twin" \
  "$(git -C "$role_origin" log -1 --format='%(trailers:key=Clerk-End)' "${role_cn}")"
if git -C "$role_origin" diff --quiet "main...${role_cn}"; then
  pass "and its net diff is empty"
else
  fail "and its net diff is empty"
fi
if [ "$(git -C "$role_work" rev-parse HEAD)" = "$role_local" ] && [ -f "${role_work}/docs/plans/role-draft.md" ]; then
  pass "the local branch and its drafts are untouched"
else
  fail "the local branch and its drafts are untouched"
fi
out="$(role_run ./joharness.sh clerk)"
refute "the next clerk report lists it in flight no more" "${role_cn}  tip-0h  in-flight" "$out"
expect "and names it ended" "${role_cn}  tip-0h  ended" "$out"
# No row of yours: the check stops and ends nothing. An unpushed branch, so a
# push that should not happen would succeed and show.
git -C "$role_work" checkout -q -b "clerk-${role_today}-q"
expect "a missing own row stops" "STOP: TWIN no row of yours: clerk-${role_today}-q" \
  "$(role_last "$(role_run ./joharness.sh role clerk --twin)")"
if role_on_origin "refs/heads/clerk-${role_today}-q"; then
  fail "and pushes nothing"
else
  pass "and pushes nothing"
fi
git -C "$role_work" checkout -q "${role_cn}"
git -C "$role_work" branch -q -D "clerk-${role_today}-q"
rm -f "${role_work}/docs/plans/role-draft.md"

# --- clerk: twins by issue (plan clerk-twin-by-issue) -------------------------
# A claim names the issues a pass takes; a pass loses only those another holds.
# Branch names sort AGAINST the claim order here, so a check still going by
# name alone fails these cases.
git -C "$role_origin" for-each-ref --format='%(refname)' 'refs/heads/clerk-[0-9]*' |
  while IFS= read -r role_ref; do git -C "$role_origin" update-ref -d "$role_ref"; done
git -C "$role_work" checkout -q main
git -C "$role_work" fetch -q --prune origin
# <branch> <Issues value, empty = none> <seconds ago> — a pushed clerk branch.
role_clerk_at() {
  local d="@$(( $(date +%s) - $3 ))"
  git -C "$role_twin" fetch -q origin
  git -C "$role_twin" checkout -q --no-track -b "$1" origin/main
  if [ -n "$2" ]; then
    GIT_COMMITTER_DATE="$d" GIT_AUTHOR_DATE="$d" git -C "$role_twin" commit -q --allow-empty \
      -m "clerk: claim issues on $1" -m "Issues: $2"
  else
    GIT_COMMITTER_DATE="$d" GIT_AUTHOR_DATE="$d" git -C "$role_twin" commit -q --allow-empty -m "unclaimed"
  fi
  git -C "$role_twin" push -q origin "$1"
  git -C "$role_twin" checkout -q --detach
  git -C "$role_twin" branch -q -D "$1"
}
role_clerk_gone() { git -C "$role_origin" update-ref -d "refs/heads/$1"; }
# <branch> — a fresh local clerk branch in the work clone, unpushed.
role_clerk_here() {
  git -C "$role_work" checkout -q main
  git -C "$role_work" branch -q -D "$1" 2>/dev/null || :
  git -C "$role_work" checkout -q --no-track -b "$1" origin/main
  mkdir -p "${role_work}/docs/plans"
}
role_has_end() {
  git -C "$role_origin" log -1 --format='%(trailers:key=Clerk-End)' "$1" 2>/dev/null | grep -q '^Clerk-End:'
}

# The prelude. An unclaimed pass in flight stops an ordered one, as ever.
role_clerk_at clerk-1999-02-01 '' 600
expect "an ordered prelude beside an unclaimed pass stops" "STOP: cadence   : IN FLIGHT" \
  "$(role_last "$(role_run ./joharness.sh role clerk --ordered)")"
role_clerk_gone clerk-1999-02-01
role_clerk_at clerk-1999-02-02 '801, 802' 600
out="$(role_run ./joharness.sh role clerk)"
expect "a claimed pass still stops a prelude without --ordered" "STOP: cadence   : IN FLIGHT" "$(role_last "$out")"
expect "the report names each claimed number" "claiming  : #801 (clerk-1999-02-02)" "$out"
expect "one line a number" "claiming  : #802 (clerk-1999-02-02)" "$out"
out="$(role_run ./joharness.sh role clerk --ordered)"
expect "an ordered prelude beside a claimed pass reads GO" "GO clerk-${role_today}" "$(role_last "$out")"
git -C "$role_work" checkout -q main
git -C "$role_work" branch -q -D "$(role_last "$out" | sed 's/^GO //')"
role_clerk_at clerk-1999-02-03 '' 600
expect "one unclaimed among claimed ones still stops it" "STOP: cadence   : IN FLIGHT" \
  "$(role_last "$(role_run ./joharness.sh role clerk --ordered)")"
role_clerk_gone clerk-1999-02-03

# Where --claim and --end refuse to push.
git -C "$role_work" checkout -q main
role_main="$(git -C "$role_origin" rev-parse main)"
expect "--claim on the base branch stops" "STOP: claim: main is no clerk branch" \
  "$(role_last "$(role_run ./joharness.sh role clerk --claim 811)")"
expect "--end on the base branch stops" "STOP: end: main is no clerk branch" \
  "$(role_last "$(role_run ./joharness.sh role clerk --end)")"
expect "and origin's base branch did not move" "$role_main" "$(git -C "$role_origin" rev-parse main)"
role_clerk_here clerk-1999-01-05
expect "--end on a branch origin does not hold ends nothing" \
  "STOP: end: clerk-1999-01-05 is not on origin: nothing to end" \
  "$(role_last "$(role_run ./joharness.sh role clerk --end)")"
expect "--claim with no number stops" "STOP: claim: no issue number given" \
  "$(role_last "$(role_run ./joharness.sh role clerk --claim)")"
expect "--claim with a word stops" "STOP: claim: not a number" \
  "$(role_last "$(role_run ./joharness.sh role clerk --claim twelve)")"
expect "--claim is the clerk's only" "--claim is role clerk's only" \
  "$(role_run ./joharness.sh role retro --claim 811)"

# A refused push leaves no claim, so the retry is a first claim, whatever it names.
printf '#!/bin/sh\nexit 1\n' >"${role_origin}/hooks/pre-receive"
chmod +x "${role_origin}/hooks/pre-receive"
expect "a refused claim push stops" "STOP: claim: push failed" \
  "$(role_last "$(role_run ./joharness.sh role clerk --claim 811,819)")"
rm -f "${role_origin}/hooks/pre-receive"

# Different issues: both GO, though this branch sorts FIRST and claims later.
printf 'draft\n' >"${role_work}/docs/plans/role-draft.md"
out="$(role_run ./joharness.sh role clerk --claim 811,812)"
expect "different issues: the later claim reads GO" "GO clerk-1999-01-05" "$(role_last "$out")"
refute "and drops nothing" "dropped   :" "$out"
expect "the claim is on origin" "Issues: 811, 812" \
  "$(git -C "$role_origin" log -1 --format='%(trailers:key=Issues)' clerk-1999-01-05)"
if git -C "$role_origin" diff --quiet main clerk-1999-01-05 && [ -f "${role_work}/docs/plans/role-draft.md" ]; then
  pass "its commit is empty and the draft stays a draft"
else
  fail "its commit is empty and the draft stays a draft"
fi
rm -f "${role_work}/docs/plans/role-draft.md"
git -C "$role_work" checkout -q --no-track -B clerk-1999-02-02 origin/clerk-1999-02-02
expect "different issues: the earlier claim, sorting last, reads GO too" "GO clerk-1999-02-02" \
  "$(role_last "$(role_run ./joharness.sh role clerk --twin)")"
git -C "$role_work" checkout -q clerk-1999-01-05
expect "a second claim on one branch stops" "STOP: claim: clerk-1999-01-05 already claims #811, #812" \
  "$(role_last "$(role_run ./joharness.sh role clerk --claim 813)")"
if role_has_end clerk-1999-01-05; then fail "and ends nothing"; else pass "and ends nothing"; fi

# A claim push that landed and was read as failed: the local ref never moved.
role_claimed="$(git -C "$role_work" rev-parse HEAD)"
git -C "$role_work" reset -q --hard HEAD~1
expect "--twin names the claim to run again, never GO" \
  "STOP: TWIN clerk-1999-01-05 lacks its own claim locally: run --claim 811,812 again" \
  "$(role_last "$(role_run ./joharness.sh role clerk --twin)")"
expect "other numbers than that claim still stop" "already claims #811, #812" \
  "$(role_last "$(role_run ./joharness.sh role clerk --claim 811)")"
printf 'x\n' >"${role_work}/role-own.txt"
commit_all "$role_work" "own work, not under the claim"
expect "a HEAD with work of its own is not moved" "already claims #811, #812" \
  "$(role_last "$(role_run ./joharness.sh role clerk --claim 811,812)")"
expect "and --twin says merge, the claim it would refuse unsaid" \
  "STOP: TWIN clerk-1999-01-05 on origin holds commits HEAD lacks: merge it in" \
  "$(role_last "$(role_run ./joharness.sh role clerk --twin)")"
git -C "$role_work" reset -q --hard HEAD~1
# The same name in another clone: two passes cut before either pushed.
role_mark="$(cat "${role_work}/.git/joharness-clerk-pass")"
printf 'another clone\n' >"${role_work}/.git/joharness-clerk-pass"
expect "another clone's claim on this name is not taken up" \
  "STOP: claim: clerk-1999-01-05 on origin is another pass" \
  "$(role_last "$(role_run ./joharness.sh role clerk --claim 811,812)")"
expect "nor read GO by --twin" "STOP: TWIN clerk-1999-01-05 on origin is another pass" \
  "$(role_last "$(role_run ./joharness.sh role clerk --twin)")"
expect "nor ended by --end" "STOP: end: clerk-1999-01-05 on origin is another pass" \
  "$(role_last "$(role_run ./joharness.sh role clerk --end)")"
expect "origin's claim stands" "$role_claimed" "$(git -C "$role_origin" rev-parse clerk-1999-01-05)"
printf '%s\n' "$role_mark" >"${role_work}/.git/joharness-clerk-pass"
expect "the same claim again picks its own up" "GO clerk-1999-01-05" \
  "$(role_last "$(role_run ./joharness.sh role clerk --claim 811,812)")"
expect "and the local branch holds it" "$role_claimed" "$(git -C "$role_work" rev-parse HEAD)"
expect "a claim carries its clone's own mark" "Clerk-Pass: ${role_mark}" \
  "$(git -C "$role_work" log -1 --format='%(trailers:key=Clerk-Pass)')"

# Origin ahead of HEAD with the claim in both: no lost claim, another remedy.
role_ahead="$(git -C "$role_work" commit-tree 'HEAD^{tree}' -p HEAD -m "a web edit")"
git -C "$role_work" push -q origin "${role_ahead}:refs/heads/clerk-1999-01-05"
expect "origin ahead of HEAD: --twin says merge, not claim" \
  "STOP: TWIN clerk-1999-01-05 on origin holds commits HEAD lacks: merge it in" \
  "$(role_last "$(role_run ./joharness.sh role clerk --twin)")"
git -C "$role_work" merge -q --ff-only origin/clerk-1999-01-05

# An unclaimed pass sorting first by name stops no claimed one.
role_clerk_at clerk-1998-12-31 '' 5000
expect "an unclaimed pass sorting first is in flight" "clerk-1998-12-31  tip-1h  in-flight" \
  "$(git -C "$role_work" fetch -q origin; role_run ./joharness.sh clerk)"
expect "a claimed pass beside an unclaimed one reads GO" "GO clerk-1999-01-05" \
  "$(role_last "$(role_run ./joharness.sh role clerk --twin)")"
role_clerk_gone clerk-1998-12-31

# An unclaimed pass beside a claimed one stops whole, whatever its name.
role_clerk_here clerk-1999-01-02
git -C "$role_work" -c user.name=t -c user.email=t@t commit -q --allow-empty -m "unclaimed"
git -C "$role_work" push -q origin clerk-1999-01-02
expect "an unclaimed pass stops for a claimed one" "STOP: TWIN clerk-1999-02-02" \
  "$(role_last "$(role_run ./joharness.sh role clerk --twin)")"
role_clerk_gone clerk-1999-01-02

# One shared number: only the later drops it, and only it.
role_clerk_gone clerk-1999-01-05
role_clerk_here clerk-1999-01-06
out="$(role_run ./joharness.sh role clerk --claim 802,821)"
expect "one shared number: the later still reads GO" "GO clerk-1999-01-06" "$(role_last "$out")"
expect "and drops the shared one" "dropped   : #802 held by clerk-1999-02-02" "$out"
refute "and only it" "dropped   : #821" "$out"
git -C "$role_work" checkout -q clerk-1999-02-02
out="$(role_run ./joharness.sh role clerk --twin)"
expect "the earlier keeps it" "GO clerk-1999-02-02" "$(role_last "$out")"
refute "and drops nothing itself" "dropped   :" "$out"
role_clerk_gone clerk-1999-01-06

# A pass whose local branch went another way than its claim can still end.
role_clerk_here clerk-1999-01-11
role_run ./joharness.sh role clerk --claim 841 >/dev/null
git -C "$role_work" reset -q --hard HEAD~1
printf 'x\n' >"${role_work}/role-astray.txt"
commit_all "$role_work" "a plan beside the claim"
expect "--end on a strayed local branch ends the pass" "GO clerk-1999-01-11 (ended)" \
  "$(role_last "$(role_run ./joharness.sh role clerk --end)")"
# A name used before in this clone, its old claim landed: the new one is new.
role_clerk_here clerk-1999-01-13
role_run ./joharness.sh role clerk --claim 851 >/dev/null
git -C "$role_twin" fetch -q origin
git -C "$role_twin" checkout -q --detach origin/main
git -C "$role_twin" merge -q --no-ff -m "an old pass lands" origin/clerk-1999-01-13
git -C "$role_twin" push -q origin HEAD:main
role_clerk_gone clerk-1999-01-13
git -C "$role_work" fetch -q --prune origin
role_clerk_here clerk-1999-01-13
expect "a reused name claims afresh" "GO clerk-1999-01-13" \
  "$(role_last "$(role_run ./joharness.sh role clerk --claim 852)")"
expect "with the new number on origin" "Issues: 852" \
  "$(git -C "$role_origin" log -1 --format='%(trailers:key=Issues)' clerk-1999-01-13)"
role_clerk_gone clerk-1999-01-13
# An unclaimed pushed pass: --end twice.
role_clerk_here clerk-1999-01-12
git -C "$role_work" commit -q --allow-empty -m "unclaimed"
git -C "$role_work" push -q origin clerk-1999-01-12
role_run ./joharness.sh role clerk --end >/dev/null
expect "--end again on an unclaimed pass is no other pass" "GO clerk-1999-01-12 (ended already)" \
  "$(role_last "$(role_run ./joharness.sh role clerk --end)")"

# Every number shared: the later ends.
role_clerk_here clerk-1999-01-07
out="$(role_run ./joharness.sh role clerk --claim 801)"
expect "every number shared: the later stops" "STOP: TWIN clerk-1999-02-02" "$(role_last "$out")"
if role_has_end clerk-1999-01-07; then pass "and its pass is ended on origin"; else fail "and its pass is ended on origin"; fi
expect "and reads ended" "clerk-1999-01-07  tip-0h  ended" "$(role_run ./joharness.sh clerk)"
expect "--end on an ended pass is harmless" "GO clerk-1999-01-07 (ended already)" \
  "$(role_last "$(role_run ./joharness.sh role clerk --end)")"

# A number a plan on the base names is dropped: a merged pass is no row.
git -C "$role_twin" fetch -q origin
git -C "$role_twin" checkout -q --detach origin/main
mkdir -p "${role_twin}/docs/plans"
printf -- '---\nplan: role-based\nissue: 831\n---\n' >"${role_twin}/docs/plans/role-based.md"
commit_all "$role_twin" "a plan lands on the base"
git -C "$role_twin" push -q origin HEAD:main
role_clerk_here clerk-1999-01-08
out="$(role_run ./joharness.sh role clerk --claim 831,832)"
expect "a number the base names is dropped" "dropped   : #831 held by origin/main" "$out"
expect "and the rest go on" "GO clerk-1999-01-08" "$(role_last "$out")"
role_clerk_here clerk-1999-01-09
out="$(role_run ./joharness.sh role clerk --claim 831)"
expect "every number named by the base: STOP names it" "STOP: TWIN origin/main" "$(role_last "$out")"
if role_has_end clerk-1999-01-09; then pass "and that pass is ended too"; else fail "and that pass is ended too"; fi
role_clerk_here clerk-1999-01-10
expect "losses to the base and a clerk: STOP names the clerk" "STOP: TWIN clerk-1999-02-02" \
  "$(role_last "$(role_run ./joharness.sh role clerk --claim 831,801)")"

# --end: a claimed pass with no plan to write.
git -C "$role_work" checkout -q clerk-1999-01-08
out="$(role_run ./joharness.sh role clerk --end)"
expect "--end reads GO ended" "GO clerk-1999-01-08 (ended)" "$(role_last "$out")"
if role_has_end clerk-1999-01-08 && git -C "$role_origin" diff --quiet "main...clerk-1999-01-08"; then
  pass "a Clerk-End: tip with an empty net diff on origin"
else
  fail "a Clerk-End: tip with an empty net diff on origin"
fi
refute "and its numbers are free" "(clerk-1999-01-08)" "$(role_run ./joharness.sh clerk)"
git -C "$role_work" checkout -q main
role_clerk_gone clerk-1999-02-02

# --- role_line under pipefail -----------------------------------------------
out="$(sed -n '/^role_line() /p' "${ROOT}/joharness.sh" >"${TMP}/pe_rl.sh"
  bash -c 'set -o pipefail; . "$1"; ROLE_OUT="$(yes "GO a line" | head -n 200000)"; role_line "^GO"; echo "rc=$?"' _ "${TMP}/pe_rl.sh" 2>&1)"
expect "role_line on a large report does not exit 141" "rc=0" "$out"
PATH="$role_path"
