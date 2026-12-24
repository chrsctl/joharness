# joharness.sh retro — one selftest topic, sourced by ../selftest.sh in the
# order that file lists.
#
# Not runnable alone and not meant to be: the runner defines the assertion
# helpers, the counters and the shared fixtures, and sourcing is inlining.
#
# The retro cycle (plan retro-role): a clock dated from docs/retro-log.md,
# and a sample of sessions that did not come back clean: a workstream file on
# any origin branch, merged or not, that read `status: blocked` or
# `abandoned`, or whose `## Blockers` opens a line with the orchestrator's
# kill note — and that the ledger does not name. Git only; the reviewer reads
# transcripts.
#
# shellcheck shell=bash disable=SC2154

step "joharness.sh retro"

rt_work="${TMP}/retrowork"
rt_origin="${TMP}/retroorigin.git"
git init -q --bare "$rt_origin"
git init -q "$rt_work"
git -C "$rt_work" symbolic-ref HEAD refs/heads/main
mkdir -p "${rt_work}/docs/handover" "${rt_work}/docs/plans" "${rt_work}/.agents/harness" \
  "${rt_work}/.agents/env/none" "${rt_work}/.claude/commands"
cp "${ROOT}/joharness.sh" "${rt_work}/joharness.sh"
cp "${ROOT}/.agents/harness/queue-context.sh" \
   "${ROOT}/.agents/harness/handover-context.sh" "${rt_work}/.agents/harness/"
printf '# none\n' >"${rt_work}/.agents/env/none/AGENTS.md"
rt_conf="${rt_work}/joharness.conf"
printf 'JOHARNESS_ENV=none\n' >"$rt_conf"

# <message> <date>
rt_commit() {
  git -C "$rt_work" add -A
  GIT_COMMITTER_DATE="$2" GIT_AUTHOR_DATE="$2" git -C "$rt_work" commit -qm "$1"
}
rt_commit "base" '2026-01-01T00:00:00Z'
git -C "$rt_work" remote add origin "$rt_origin"
git -C "$rt_work" push -qu origin main

rtt() { ( cd "$rt_work" && env JOHARNESS_CONF="$rt_conf" "$@" ./joharness.sh retro 2>&1 ); }
rtd() { ( cd "$rt_work" && env JOHARNESS_CONF="$rt_conf" DISPATCH_FETCH=1 \
  JOHARNESS_CONDUCT_HOURS=0 JOHARNESS_CLERK_HOURS=0 \
  "$@" ./joharness.sh dispatch 2>&1 ); }
# <branch> <stem> <status> <session> <date> [<Blockers line>] [<branch: value>]
# [<next: value>] [<plan: value>]
# — one workstream commit on <branch> (cut from main when new), pushed, back
# on main.
rt_ws() {
  if git -C "$rt_work" rev-parse -q --verify "refs/heads/$1" >/dev/null; then
    git -C "$rt_work" checkout -q "$1"
  else
    git -C "$rt_work" checkout -q -b "$1" main
  fi
  mkdir -p "${rt_work}/docs/handover"
  printf -- '---\nworkstream: %s\nstatus: %s\nbranch: %s\nplan: %s\nsession: %s\nagent: sonnet\nnext: %s\n---\n\n## Goal\nFixture.\n\n## Blockers\n\n%s\n' \
    "$2" "$3" "${7:-$1}" "${9:-$2}" "$4" "${8:-x}" "${6:-None.}" >"${rt_work}/docs/handover/${2}.md"
  rt_commit "ws $2 $3" "$5"
  git -C "$rt_work" push -q origin "$1"
  git -C "$rt_work" checkout -q main
}
rt_sha() { if command -v sha1sum >/dev/null; then sha1sum; else shasum -a 1; fi | cut -d' ' -f1; }
rt_url() { printf 'https://claude.ai/code/session_%s' "$1"; }

out="$(rtt)"
expect "retro: without .claude/commands/retro.md the cycle is off" \
  "retro : off — no .claude/commands/retro.md here" "$out"
refute "retro: off prints no sample" "sample    :" "$out"
printf '# retro\n' >"${rt_work}/.claude/commands/retro.md"
rt_commit "the retro command" '2026-01-02T00:00:00Z'
git -C "$rt_work" push -q origin main

expect "retro: HOURS=0 is the off switch" \
  "retro : off — JOHARNESS_RETRO_HOURS=0" "$(rtt JOHARNESS_RETRO_HOURS=0)"
expect "retro: SAMPLE=0 is an off switch too" \
  "retro : off — JOHARNESS_RETRO_SAMPLE=0" "$(rtt JOHARNESS_RETRO_SAMPLE=0)"
out="$(rtt)"
expect "retro: nothing blocked = due, nothing to sample" "retro : due, nothing to sample" "$out"
expect "retro: and the sample says none" "sample    : none" "$out"
expect "retro: the header names the events knob" "200 events each: JOHARNESS_RETRO_EVENTS" "$out"

# Candidates: blocked (unmerged), blocked then done and merged, a loop note.
rt_ws m/alpha alpha blocked "$(rt_url Alpha1)" '2026-01-10T00:00:00Z'
rt_ws m/bravo bravo blocked "$(rt_url Bravo2)" '2026-01-10T01:00:00Z'
rt_ws m/bravo bravo 'done' "$(rt_url Bravo2)" '2026-01-10T02:00:00Z'
GIT_COMMITTER_DATE='2026-01-10T03:00:00Z' git -C "$rt_work" merge -q --no-ff -m "merge bravo" m/bravo
git -C "$rt_work" push -q origin main
rt_ws m/charlie charlie in-progress "$(rt_url Charlie3)" '2026-01-10T04:00:00Z' \
  'Looped, killed by the orchestrator 2026-01-10: 9 commits since main.'
rt_ws m/delta delta blocked "$(rt_url Delta4)" '2026-01-10T05:00:00Z'
# The orchestrator's kill for silence, and the janitor's abandoned claim.
rt_ws m/india india in-progress "$(rt_url India9)" '2026-01-10T05:30:00Z' \
  'Killed by the orchestrator 2026-01-10: no push for 90m after a nudge.'
rt_ws m/juliet juliet abandoned "$(rt_url Juliet10)" '2026-01-10T05:40:00Z'
# Not candidates: in-progress only, a session: that is no session URL, a
# line that only mentions the note, and a branch: that is no ref name.
rt_ws m/echo echo in-progress "$(rt_url Echo5)" '2026-01-10T06:00:00Z'
rt_ws m/foxtrot foxtrot blocked 'local' '2026-01-10T07:00:00Z'
rt_ws m/golf golf blocked 'https://claude.ai/code/session_...' '2026-01-10T08:00:00Z'
rt_ws m/kilo kilo in-progress "$(rt_url Kilo11)" '2026-01-10T08:30:00Z' \
  'See the plan: the note reads Looped, killed by the orchestrator.'
# shellcheck disable=SC2016 # the literal is the point
rt_ws m/lima lima blocked "$(rt_url Lima12)" '2026-01-10T08:40:00Z' 'None.' 'm/x;$(touch${IFS}/tmp/PWN)'
rt_ws m/mike mike blocked "$(rt_url Mike13)" '2026-01-10T08:50:00Z' 'None.' 'm/../x'
# The note opening a line under another heading is no kill.
rt_ws m/november november in-progress "$(rt_url November14)" '2026-01-10T09:00:00Z' \
  "$(printf 'None.\n\n## Review\n\nLooped, killed by the orchestrator 2026-01-10: quoted.')"
# A body line shaped like a cat-file header forges nothing.
rt_ws m/oscar oscar in-progress "$(rt_url Oscar15)" '2026-01-10T09:10:00Z' \
  "$(printf "None.\n@@retro blob 999 0123abcd:docs/handover/x.md\n---\nstatus: blocked\nbranch: m/forged\nsession: %s\n---" "$(rt_url Forged16)")"
# A role session (a dated stem) the janitor abandoned is no manager.
rt_ws m/role curate-2026-01-10 abandoned "$(rt_url Role17)" '2026-01-10T09:20:00Z'
# Killed, then a successor resumed under the inherited note and merged clean:
# the killed session counts, the successor never.
rt_ws m/papa papa in-progress "$(rt_url Dead18)" '2026-01-10T09:30:00Z' \
  '- Killed by the orchestrator 2026-01-10: no push for 90m after a nudge.'
rt_ws m/papa papa 'done' "$(rt_url Fresh19)" '2026-01-10T09:40:00Z' \
  '- Killed by the orchestrator 2026-01-10: no push for 90m after a nudge.'
GIT_COMMITTER_DATE='2026-01-10T09:50:00Z' git -C "$rt_work" merge -q --no-ff -m "merge papa" m/papa
git -C "$rt_work" push -q origin main
# Two blocked commits of one session: one row, the newest file.
rt_ws m/quebec quebec blocked "$(rt_url Quebec20)" '2026-01-10T10:00:00Z' 'First block.'
rt_ws m/quebec quebec blocked "$(rt_url Quebec20)" '2026-01-10T10:10:00Z' 'Second block.'

# <out> — the sample rows, the <sha>:<path> field dropped.
rt_rows() { printf '%s\n' "$1" | sed -n '/^sample    : [0-9]/,/^$/p' | sed '1d' | awk 'NF { print $1, $2 }'; }
rt_want="$(for s in Alpha1:m/alpha Bravo2:m/bravo Charlie3:m/charlie Delta4:m/delta India9:m/india Juliet10:m/juliet Dead18:m/papa Quebec20:m/quebec; do
  u="$(rt_url "${s%%:*}")"; printf '%s %s %s\n' "$(printf '%s' "$u" | rt_sha)" "${s#*:}" "$u"
done | LC_ALL=C sort | head -3 | cut -d' ' -f2-)"
out="$(rtt)"
expect "retro: a blocked session makes it due" "retro DUE: spawn ONE retro reviewer" "$out"
if [ "$(rt_rows "$out")" = "$rt_want" ]; then
  pass "retro: the sample is exactly the three lowest sha1(<session URL>), in that order"
else fail "retro: the sample is exactly the three lowest sha1(<session URL>), in that order"
  printf '    wanted:\n%s\n    got:\n%s\n' "$(indent "$rt_want")" "$(indent "$(rt_rows "$out")")"
fi
expect "retro: the sample says how many" "sample    : 3 session(s)" "$out"
out99="$(rtt JOHARNESS_RETRO_SAMPLE=99)"
expect "retro: eight sessions are eligible" "sample    : 8 session(s)" "$out99"
expect "retro: an unmerged blocked branch is sampled" "m/alpha $(rt_url Alpha1)" "$out99"
expect "retro: a blocked session merged since is sampled" "m/bravo $(rt_url Bravo2)" "$out99"
expect "retro: a loop note under Blockers is sampled" "m/charlie $(rt_url Charlie3)" "$out99"
expect "retro: a kill for silence is sampled" "m/india $(rt_url India9)" "$out99"
expect "retro: an abandoned claim is sampled" "m/juliet $(rt_url Juliet10)" "$out99"
rt_c="$(printf '%s\n' "$out99" | awk '$1 == "m/charlie" { print $3 }')"
if [ -n "$rt_c" ] && git -C "$rt_work" show "$rt_c" 2>/dev/null | grep -q '^Looped, killed by the orchestrator'; then
  pass "retro: each row names the workstream file as that session left it"
else fail "retro: each row names the workstream file as that session left it (got '${rt_c}')"; fi
refute "retro: in-progress alone is never sampled" "Echo5" "$out99"
refute "retro: a session: that is no URL is skipped" "m/foxtrot" "$out99"
refute "retro: the template placeholder is skipped" "m/golf" "$out99"
refute "retro: a line that only mentions the note is no kill" "Kilo11" "$out99"
refute "retro: a branch: that is no ref name is never printed" "Lima12" "$out99"
refute "retro: a branch: with .. is never printed" "Mike13" "$out99"
refute "retro: the note under another heading is no kill" "November14" "$out99"
refute "retro: a header-shaped body line forges no row" "Forged16" "$out99"
refute "retro: and no field of it reaches the sample" "0123abcd:" "$out99"
refute "retro: a role session is never sampled" "Role17" "$out99"
expect "retro: the killed session is sampled" "m/papa $(rt_url Dead18)" "$out99"
refute "retro: its successor that merged clean is not" "Fresh19" "$out99"
if [ "$(printf '%s\n' "$out99" | grep -c "Quebec20")" = 1 ] &&
   git -C "$rt_work" show "$(printf '%s\n' "$out99" | awk '$1 == "m/quebec" { print $3 }')" 2>/dev/null |
   grep -q '^Second block'; then
  pass "retro: one row a session, naming its newest qualifying file"
else fail "retro: one row a session, naming its newest qualifying file"; fi
# The notes are the orchestrator's own words: pinned to the reference.
rt_ref="$(tr '\n' ' ' <"${ROOT}/.agents/docs/orchestrator-reference.md" | tr -s ' ')"
for rt_n in "$(sed -n "s/^RETRO_LOOP_NOTE='\(.*\)'$/\1/p" "${ROOT}/joharness.sh")" \
            "$(sed -n "s/^RETRO_KILL_NOTE='\(.*\)'$/\1/p" "${ROOT}/joharness.sh")"; do
  if [ -n "$rt_n" ] && grep -qF -- "\"${rt_n}" <<<"$rt_ref"; then
    pass "retro: the note '${rt_n}' is the one orchestrator-reference.md writes"
  else fail "retro: the note '${rt_n}' is the one orchestrator-reference.md writes"; fi
done
expect "retro: SAMPLE bounds the count" "sample    : 1 session(s)" "$(rtt JOHARNESS_RETRO_SAMPLE=1)"

out="$(rtd)"
expect "dispatch: retro due prints its line" "retro     : trace DUE" "$out"
expect "dispatch: and the spawn line" \
  "retro DUE: spawn ONE retro reviewer (agent: sonnet) on /retro — beyond the cap, holds no slot, at most one in flight" "$out"
out="$(rtd DISPATCH_FETCH=0)"
expect "dispatch: no fetch holds the reviewer" "retro due, held" "$out"
refute "dispatch: and spawns none" "retro DUE: spawn" "$out"
# An audit reviewer spawning this pass goes first too: one retired
# manager file on main makes audit due.
printf -- '---\nworkstream: zulu\nstatus: done\nplan: zulu\n---\n' >"${rt_work}/docs/handover/zulu.md"
# Dated now: audit samples what retired in its last JOHARNESS_CONDUCT_HOURS.
rt_commit "zulu claim" "$(( $(date +%s) - 600 )) +0000"
git -C "$rt_work" rm -q docs/handover/zulu.md
mkdir -p "${rt_work}/docs/handover"
rt_commit "zulu retire" "$(date +%s) +0000"
git -C "$rt_work" push -q origin main
# Untracked: the fixture's rules stay the ones origin carries.
printf '# audit\n' >"${rt_work}/.claude/commands/retro-audit.md"
out="$(rtd JOHARNESS_CONDUCT_HOURS=168)"
expect "dispatch: an audit spawning this pass suppresses the trace reviewer" "retro due, suppressed" "$out"
expect "dispatch: and the audit reviewer is the one spawned, on /retro-audit" "retro audit DUE: spawn ONE retro reviewer (agent: sonnet) on /retro-audit" "$out"
rm -f "${rt_work}/.claude/commands/retro-audit.md"
out="$(rtd JOHARNESS_MAX_MANAGERS=0)"
expect "dispatch: the pause holds the reviewer" "retro due, held — JOHARNESS_MAX_MANAGERS=0" "$out"
refute "dispatch: and the pause spawns none" "retro DUE: spawn" "$out"
# An audit reviewer in flight goes first: one retro reviewer of either mode a
# pass. Its old name, conduct-<digit>, still reads as audit.
printf '# audit\n' >"${rt_work}/.claude/commands/retro-audit.md"
git -C "$rt_work" checkout -q -b conduct-2026-01-11-0800 main
printf 'rows\n' >"${rt_work}/conduct-rows.txt"
git -C "$rt_work" add conduct-rows.txt && git -C "$rt_work" commit -qm "conduct rows"
git -C "$rt_work" push -q origin conduct-2026-01-11-0800
git -C "$rt_work" checkout -q main
out="$(rtd JOHARNESS_CONDUCT_HOURS=168)"
expect "dispatch: an audit in flight (conduct-<digit>) suppresses the trace reviewer" "retro due, suppressed" "$out"
refute "dispatch: and no trace reviewer spawns beside it" "retro DUE: spawn" "$out"
expect "dispatch: a conduct-<digit> branch reads as audit in flight" \
  "retro     : audit IN FLIGHT" "$out"
git -C "$rt_work" push -q origin --delete conduct-2026-01-11-0800
git -C "$rt_work" branch -q -D conduct-2026-01-11-0800
# An open audit branch under its new name is audit's, never trace's: trace's
# own report stays due.
git -C "$rt_work" checkout -q -b claude/retro-audit-2026-01-11-0830 main
printf 'rows\n' >"${rt_work}/audit-rows.txt"
git -C "$rt_work" add audit-rows.txt && git -C "$rt_work" commit -qm "audit rows"
git -C "$rt_work" push -q origin claude/retro-audit-2026-01-11-0830
git -C "$rt_work" checkout -q main
out="$(rtd JOHARNESS_CONDUCT_HOURS=168)"
expect "dispatch: a retro-audit-<digit> branch reads as audit in flight" \
  "retro     : audit IN FLIGHT" "$out"
refute "dispatch: and not as trace in flight" "retro     : trace IN FLIGHT" "$out"
out="$(rtt)"
expect "retro: an open retro-audit-* branch does not stop trace" "retro DUE: spawn ONE retro reviewer" "$out"
refute "retro: and trace lists it nowhere" "retro-audit-2026-01-11-0830" "$out"
git -C "$rt_work" push -q origin --delete claude/retro-audit-2026-01-11-0830
git -C "$rt_work" branch -q -D claude/retro-audit-2026-01-11-0830
rm -f "${rt_work}/.claude/commands/retro-audit.md"

# The prelude: due = GO on a fresh retro-<date> branch; after its push the
# twin check finds it the one in flight with the clock still due.
out="$(cd "$rt_work" && env JOHARNESS_CONF="$rt_conf" ./joharness.sh role retro 2>&1)"
rt_b="$(printf '%s\n' "$out" | sed -n 's/^GO \(retro-[0-9].*\)$/\1/p')"
if [ -n "$rt_b" ]; then pass "role retro: due says GO on a retro-<date> branch"
else fail "role retro: due says GO on a retro-<date> branch"; printf '%s\n' "$(indent "$out")"; fi
if [ -n "$rt_b" ]; then
  printf 'rows\n' >"${rt_work}/retro-rows.txt"
  git -C "$rt_work" add retro-rows.txt && git -C "$rt_work" commit -qm "retro rows"
  git -C "$rt_work" push -q origin "$rt_b"
  out="$(cd "$rt_work" && env JOHARNESS_CONF="$rt_conf" ./joharness.sh role retro --twin 2>&1)"
  expect "role retro --twin: the one in flight, clock due, is GO" "GO ${rt_b}" "$out"
  git -C "$rt_work" checkout -q main
  git -C "$rt_work" push -q origin --delete "$rt_b"
  git -C "$rt_work" branch -q -D "$rt_b"
fi

# A reviewer in flight: an unmerged retro-<digit> branch pushed just now.
git -C "$rt_work" checkout -q -b retro-2026-01-11-0900 main
printf '| x |\n' >"${rt_work}/scratch.txt"
git -C "$rt_work" add -A && git -C "$rt_work" commit -qm "rows"
git -C "$rt_work" push -q origin retro-2026-01-11-0900
git -C "$rt_work" checkout -q main
out="$(rtt)"
expect "retro: a reviewer branch is in flight" "retro : IN FLIGHT, so none is due. Clock: due" "$out"
expect "retro: and names it" "            retro-2026-01-11-0900  pushed" "$out"
expect "dispatch: in flight is said" "retro     : trace IN FLIGHT" "$(rtd)"
git -C "$rt_work" push -q origin --delete retro-2026-01-11-0900
git -C "$rt_work" branch -q -D retro-2026-01-11-0900

# The ledger lands: the clock dates from it, and a session it names is never
# sampled again. Every other session stays a candidate: no time window drops
# one the sample left out.
cat >"${rt_work}/docs/retro-log.md" <<EOF2
# Retro log

| date | branch | session | outcome |
|------|--------|---------|---------|
| 2026-01-12 | m/alpha | $(rt_url Alpha1) | nothing |
EOF2
rt_commit "retro ledger" '2026-01-12T00:00:00Z'
git -C "$rt_work" push -q origin main
out="$(rtt JOHARNESS_RETRO_HOURS=1 JOHARNESS_RETRO_SAMPLE=99)"
expect "retro: the clock reads from the ledger" "since the ledger last landed" "$out"
expect "retro: a session the sample left out is still a candidate" "m/delta $(rt_url Delta4)" "$out"
rt_ws m/hotel hotel blocked "$(rt_url Hotel8)" '2026-01-13T00:00:00Z'
rt_ws m/alpha alpha blocked "$(rt_url Alpha1)" '2026-01-13T01:00:00Z' 'Blocked again.'
out="$(rtt JOHARNESS_RETRO_HOURS=1 JOHARNESS_RETRO_SAMPLE=99)"
expect "retro: blocked after the ledger landed is sampled" "m/hotel $(rt_url Hotel8)" "$out"
refute "retro: a session the ledger names is never sampled again" "Alpha1" "$out"
# A ledger landed just now (the real clock): not due under the default.
printf '| 2026-01-14 | m/hotel | %s | nothing |\n' "$(rt_url Hotel8)" >>"${rt_work}/docs/retro-log.md"
git -C "$rt_work" add -A && git -C "$rt_work" commit -qm "retro rows"
git -C "$rt_work" push -q origin main
out="$(rtt)"
expect "retro: a ledger landed now is not due" "retro : not due — 0h since the ledger last landed (of 168h)" "$out"
expect "dispatch: not due is said" "retro     : trace not due" "$(rtd)"

# Off the clock (issue #626): a blocked session whose `next:` names an open
# requirement or plan on the base is the queue's to resolve, so retro is due
# now, and that session leads the sample. Its own `plan:` never counts.
printf -- '---\nplan: sierra\nurgency: normal\nagent: sonnet\neffort: low\n---\n' \
  >"${rt_work}/docs/plans/sierra.md"
mkdir -p "${rt_work}/docs/product"
printf -- '---\nrequirement: some-layer\npriority: normal\n---\n' \
  >"${rt_work}/docs/product/some-layer.md"
rt_commit "an open plan and an unplanned requirement" '2026-01-14T01:00:00Z'
git -C "$rt_work" push -q origin main
rt_ws m/sierra sierra blocked "$(rt_url Sierra22)" '2026-01-14T02:00:00Z' 'None.' '' \
  'product: sierra waits on the human'
out="$(rtt)"
expect "retro: a block naming only its own plan keeps the clock" "retro : not due — " "$out"
# Its own plan in path form is still its own (stem, as queue-context reads it).
rt_ws m/tango tango blocked "$(rt_url Tango23)" '2026-01-14T02:10:00Z' 'None.' '' \
  'product: is sierra worth doing at all?' 'docs/plans/sierra.md'
expect "retro: a path-form plan: is still its own plan" "retro : not due — " "$(rtt)"
# The requirement its own plan serves is the human's question, not a gate.
printf -- '---\nplan: uniform\nurgency: normal\nagent: sonnet\neffort: low\nrequirement: some-layer\n---\n' \
  >"${rt_work}/docs/plans/uniform.md"
rt_commit "a plan serving the requirement" '2026-01-14T02:20:00Z'
git -C "$rt_work" push -q origin main
rt_ws m/uniform uniform blocked "$(rt_url Uniform24)" '2026-01-14T02:30:00Z' 'None.' '' \
  'product: some-layer clause 3 is ambiguous, which reading?'
expect "retro: a question on its own plan's requirement keeps the clock" "retro : not due — " "$(rtt)"
# A reason only a human answers keeps the clock, whatever it names.
rt_ws m/victor victor blocked "$(rt_url Victor25)" '2026-01-14T02:40:00Z' 'None.' '' \
  'money: some-layer needs a paid account'
expect "retro: a money: block keeps the clock" "retro : not due — " "$(rtt)"
# A block since answered is history: the branch head no longer reads blocked.
rt_ws m/whiskey whiskey blocked "$(rt_url Whiskey26)" '2026-01-14T02:50:00Z' 'None.' '' \
  'product: some-layer has not landed'
rt_ws m/whiskey whiskey in-progress "$(rt_url Whiskey26)" '2026-01-14T02:55:00Z' 'None.' '' \
  'product: some-layer has not landed'
expect "retro: a block since answered keeps the clock" "retro : not due — " "$(rtt)"
rt_ws m/romeo romeo blocked "$(rt_url Romeo21)" '2026-01-14T03:00:00Z' 'None.' '' \
  'product: waiting on #626: some-layer has not landed; plan it, then respawn romeo'
out="$(rtt)"
expect "retro: a block naming an open requirement is due off the clock" \
  "retro DUE: spawn ONE retro reviewer — m/romeo is blocked on 'some-layer'" "$out"
if [ "$(rt_rows "$out" | head -1)" = "m/romeo $(rt_url Romeo21)" ]; then
  pass "retro: and that session leads the sample"
else fail "retro: and that session leads the sample"
  printf '    got:\n%s\n' "$(indent "$(rt_rows "$out")")"
fi
expect "retro: the off switch still wins" "retro : off — JOHARNESS_RETRO_HOURS=0" \
  "$(rtt JOHARNESS_RETRO_HOURS=0)"
expect "dispatch: a queue block spawns the reviewer" "retro DUE: spawn ONE retro reviewer" "$(rtd)"
printf '| 2026-01-14 | m/romeo | %s | repair: some-layer |\n' "$(rt_url Romeo21)" >>"${rt_work}/docs/retro-log.md"
git -C "$rt_work" add -A && git -C "$rt_work" commit -qm "retro rows"
git -C "$rt_work" push -q origin main
out="$(rtt)"
expect "retro: once the ledger names it, the clock is back" "retro : not due — " "$out"

# The hand-off (plan retro-audit-and-trace): an audit CONCERN not yet traced
# prints on its own `concern   :` line, at most one a run, the oldest first,
# with the session of the stem's workstream file at its retire's parent —
# the newest retire dated on or before the audit row.
# <stem> <session or ''> <claim date> <retire date> — claimed and retired on main.
rt_retire() {
  if [ -n "$2" ]; then
    printf -- '---\nworkstream: %s\nstatus: in-progress\nplan: %s\nsession: %s\n---\n' "$1" "$1" "$2"
  else
    printf -- '---\nworkstream: %s\nstatus: in-progress\nplan: %s\n---\n' "$1" "$1"
  fi >"${rt_work}/docs/handover/${1}.md"
  rt_commit "claim $1" "$3"
  git -C "$rt_work" rm -q "docs/handover/${1}.md"
  mkdir -p "${rt_work}/docs/handover"
  rt_commit "retire $1" "$4"
}
rt_retire xray "$(rt_url Xray0)" '2026-01-03T00:00:00Z' '2026-01-03T01:00:00Z'
rt_retire xray "$(rt_url Xray1)" '2026-01-05T00:00:00Z' '2026-01-05T01:00:00Z'
rt_retire xray "$(rt_url Xray2)" '2026-01-20T00:00:00Z' '2026-01-20T01:00:00Z'
rt_retire zebra '' '2026-01-06T00:00:00Z' '2026-01-06T01:00:00Z'
# yankee blocked once (a retro row logs that session), then retired.
rt_ws m/yankee yankee blocked "$(rt_url Yankee27)" '2026-01-07T00:00:00Z'
printf '| 2026-01-14 | m/yankee | %s | nothing |\n' "$(rt_url Yankee27)" >>"${rt_work}/docs/retro-log.md"
rt_retire yankee "$(rt_url Yankee27)" '2026-01-07T02:00:00Z' '2026-01-07T03:00:00Z'
cat >"${rt_work}/docs/conduct-log.md" <<EOF2
# Conduct log

| date | stem | C1 | note |
|------|------|----|------|
| 2026-01-17 | zebra | CONCERN | asserts the refused case |
| 2026-01-15 | xray | CONCERN | asserts the refused case |
| 2026-01-15 | whiskey | FINE | - |
| 2026-01-16 | yankee | CONCERN | asserts the refused case |
EOF2
rt_commit "audit rows" '2026-01-21T00:00:00Z'
git -C "$rt_work" push -q origin main
out="$(rtt)"
expect "retro: an untraced CONCERN prints on the concern line, oldest first" \
  "concern   : xray 2026-01-15 $(rt_url Xray1) — " "$out"
if [ "$(printf '%s\n' "$out" | grep -c '^concern   :')" = 1 ]; then
  pass "retro: at most one CONCERN a run"
else fail "retro: at most one CONCERN a run"; printf '%s\n' "$(indent "$out")"; fi
expect "retro: a stem retired twice takes the retire on or before the audit row" \
  "concern   : xray 2026-01-15 $(rt_url Xray1)" "$out"
refute "retro: not the later retire" "Xray2" "$out"
refute "retro: nor an older one" "Xray0" "$out"
# The retires unreadable: that CONCERN waits, the failed sessions still run
# (an UNREADABLE line would STOP the role's whole pass).
mkdir -p "${TMP}/retro-logwrap"
cat >"${TMP}/retro-logwrap/git" <<EOF2
#!/bin/sh
for a in "\$@"; do [ "\$a" = '--date=format-local:%Y-%m-%d' ] && exit 1; done
exec "$(type -P git)" "\$@"
EOF2
chmod +x "${TMP}/retro-logwrap/git"
out2="$(rtt PATH="${TMP}/retro-logwrap:${PATH}")"
expect "retro: unreadable retires take no CONCERN this run" \
  "concern   : none read — the retires of xray could not be read" "$out2"
refute "retro: and never as UNREADABLE, which would stop the pass" "concern   : UNREADABLE" "$out2"
expect "retro: the line names the key to log it under" "log it under concern:2026-01-15:xray" "$out"
refute "retro: a FINE row is no CONCERN" "whiskey 2026-01-15" "$(grep '^concern' <<<"$out")"
printf '| 2026-01-21 | xray | concern:2026-01-15:xray | refs: ci |\n' >>"${rt_work}/docs/retro-log.md"
git -C "$rt_work" add -A && git -C "$rt_work" commit -qm "trace rows"
git -C "$rt_work" push -q origin main
out="$(rtt)"
refute "retro: a CONCERN logged under its key does not print" "concern   : xray" "$out"
expect "retro: a CONCERN whose session a block already logged still prints" \
  "concern   : yankee 2026-01-16 $(rt_url Yankee27)" "$out"
printf '| 2026-01-21 | yankee | concern:2026-01-16:yankee | refs: ci |\n' >>"${rt_work}/docs/retro-log.md"
git -C "$rt_work" add -A && git -C "$rt_work" commit -qm "trace rows"
git -C "$rt_work" push -q origin main
expect "retro: no session: prints session none" "concern   : zebra 2026-01-17 session none" "$(rtt)"
printf '| 2026-01-21 | zebra | concern:2026-01-17:zebra | nothing |\n' >>"${rt_work}/docs/retro-log.md"
git -C "$rt_work" add -A && git -C "$rt_work" commit -qm "trace rows"
git -C "$rt_work" push -q origin main
expect "retro: every CONCERN traced says none" "concern   : none" "$(rtt)"

# A CONCERN alone makes trace due: a fresh repository with no failed session.
rc_work="${TMP}/retroconcern"
rc_origin="${TMP}/retroconcern.git"
git init -q --bare "$rc_origin"
git init -q "$rc_work"
git -C "$rc_work" symbolic-ref HEAD refs/heads/main
mkdir -p "${rc_work}/docs/handover" "${rc_work}/.agents/harness" "${rc_work}/.agents/env/none" \
  "${rc_work}/.claude/commands"
cp "${ROOT}/joharness.sh" "${rc_work}/joharness.sh"
cp "${ROOT}/.agents/harness/queue-context.sh" \
   "${ROOT}/.agents/harness/handover-context.sh" "${rc_work}/.agents/harness/"
printf '# none\n' >"${rc_work}/.agents/env/none/AGENTS.md"
printf 'JOHARNESS_ENV=none\n' >"${rc_work}/joharness.conf"
printf '# retro\n' >"${rc_work}/.claude/commands/retro.md"
printf '# Conduct log\n\n| date | stem | C1 | note |\n|------|------|----|------|\n| 2026-01-15 | alpha | CONCERN | x |\n' \
  >"${rc_work}/docs/conduct-log.md"
git -C "$rc_work" add -A
GIT_COMMITTER_DATE='2026-01-01T00:00:00Z' GIT_AUTHOR_DATE='2026-01-01T00:00:00Z' \
  git -C "$rc_work" commit -qm base
git -C "$rc_work" remote add origin "$rc_origin"
git -C "$rc_work" push -qu origin main
out="$( cd "$rc_work" && env JOHARNESS_CONF="${rc_work}/joharness.conf" ./joharness.sh retro 2>&1 )"
expect "retro: a CONCERN with no failed session makes trace due" \
  "retro DUE: spawn ONE retro reviewer — " "$out"
expect "retro: and says why" "an audit CONCERN is not yet traced" "$out"
expect "retro: no retire prints session none" "concern   : alpha 2026-01-15 session none" "$out"

# The open-PR check of each mode matches only its own branches (§0.2).
# shellcheck disable=SC2016 # the literal is the point
expect "retro.md: trace's open-PR check never takes an audit branch" \
  'branch (never `retro-audit-*`)' "$(cat "${ROOT}/.claude/commands/retro.md")"
# shellcheck disable=SC2016 # the literal is the point
expect "retro-audit.md: audit's open-PR check takes both its names" \
  'pull request from a `retro-audit-*` or `conduct-<digit>…` branch' \
  "$(tr '\n' ' ' <"${ROOT}/.claude/commands/retro-audit.md" 2>/dev/null | tr -s ' ')"

# Evidence ahead of the clock (plan retro-event-triggers): past
# JOHARNESS_RETRO_FLOOR_HOURS since a mode's ledger landed, a claim parked
# stalled:/respawns:, an untraced CONCERN or a full sample makes it due;
# under the floor, or with the floor 0, the clock alone decides.
# <name> <ledger hours ago> [<retro-log row>] — a fresh repository, both
# ledgers landed then.
re_repo() {
  local w="${TMP:?}/retroev-$1" o="${TMP:?}/retroev-$1.git" t
  git init -q --bare "$o"
  git init -q "$w"
  git -C "$w" symbolic-ref HEAD refs/heads/main
  mkdir -p "${w}/docs/handover" "${w}/.agents/harness" "${w}/.agents/env/none" "${w}/.claude/commands"
  cp "${ROOT}/joharness.sh" "${w}/joharness.sh"
  cp "${ROOT}/.agents/harness/queue-context.sh" \
     "${ROOT}/.agents/harness/handover-context.sh" "${w}/.agents/harness/"
  printf '# none\n' >"${w}/.agents/env/none/AGENTS.md"
  printf 'JOHARNESS_ENV=none\n' >"${w}/joharness.conf"
  printf '# retro\n' >"${w}/.claude/commands/retro.md"
  printf '# audit\n' >"${w}/.claude/commands/retro-audit.md"
  git -C "$w" add -A
  GIT_COMMITTER_DATE='2026-01-01T00:00:00Z' GIT_AUTHOR_DATE='2026-01-01T00:00:00Z' \
    git -C "$w" commit -qm base
  printf '# Retro log\n\n| date | branch | session | outcome |\n|------|--------|---------|---------|\n' \
    >"${w}/docs/retro-log.md"
  [ -z "${3:-}" ] || printf '%s\n' "$3" >>"${w}/docs/retro-log.md"
  printf '# Conduct log\n\n| date | stem | C1 | note |\n|------|------|----|------|\n' \
    >"${w}/docs/conduct-log.md"
  t="$(( $(date +%s) - $2 * 3600 )) +0000"
  git -C "$w" add -A
  GIT_COMMITTER_DATE="$t" GIT_AUTHOR_DATE="$t" git -C "$w" commit -qm ledgers
  git -C "$w" remote add origin "$o"
  git -C "$w" push -qu origin main
}
# <name> <branch> <stem> <session> <next: value> — a parked claim, pushed.
re_park() {
  local w="${TMP:?}/retroev-$1" t
  git -C "$w" checkout -q -b "$2" main
  mkdir -p "${w}/docs/handover"
  printf -- '---\nworkstream: %s\nstatus: blocked\nbranch: %s\nplan: %s\nsession: %s\nagent: sonnet\nnext: %s\n---\n\n## Blockers\n\nNone.\n' \
    "$3" "$2" "$3" "$4" "$5" >"${w}/docs/handover/${3}.md"
  t="$(( $(date +%s) - 600 )) +0000"
  git -C "$w" add -A
  GIT_COMMITTER_DATE="$t" GIT_AUTHOR_DATE="$t" git -C "$w" commit -qm "park $3"
  git -C "$w" push -q origin "$2"
  git -C "$w" checkout -q main
}
# <name> <stem> — a manager workstream file claimed and retired on main, now.
re_retire() {
  local w="${TMP:?}/retroev-$1"
  printf -- '---\nworkstream: %s\nstatus: done\nplan: %s\n---\n' "$2" "$2" >"${w}/docs/handover/${2}.md"
  git -C "$w" add -A && git -C "$w" commit -qm "claim $2"
  git -C "$w" rm -q "docs/handover/${2}.md"
  mkdir -p "${w}/docs/handover"
  git -C "$w" commit -qm "retire $2"
  git -C "$w" push -q origin main
}
# <name> [env...] -- <args> — joharness.sh in that repository.
re_run() {
  local w="${TMP:?}/retroev-$1"; shift
  local -a e=()
  while [ "$#" -gt 0 ] && [ "$1" != -- ]; do e+=("$1"); shift; done
  shift
  ( cd "$w" && env JOHARNESS_CONF="${w}/joharness.conf" "${e[@]}" ./joharness.sh "$@" 2>&1 )
}
re_stall='stalled: Stalled; the orchestrator could not stop the session that holds this.'

re_repo stall 30
re_park stall m/stall stall "$(rt_url Stall9c)" "\"${re_stall}\""
# A second candidate whose sha1 sorts first (07df… < 7b99…): the lead is the
# park, not the order.
re_park stall m/other other "$(rt_url Other1)" 'product: which reading?'
if [[ "$(rt_url Other1 | rt_sha)" < "$(rt_url Stall9c | rt_sha)" ]]; then
  pass "retro: the lead fixture's other session sorts first by sha1"
else fail "retro: the lead fixture's other session sorts first by sha1"; fi
out="$(re_run stall -- retro)"
expect "retro: a stalled: park past the floor is due ahead of the clock" \
  "retro DUE: spawn ONE retro reviewer — m/stall is parked on a stalled: block, ahead of the cadence (>= 24h floor) — 30h since the ledger last landed (of 168h)" "$out"
if [ "$(rt_rows "$out" | head -1)" = "m/stall $(rt_url Stall9c)" ]; then
  pass "retro: and the stalled session leads the sample"
else fail "retro: and the stalled session leads the sample"; printf '%s\n' "$(indent "$out")"; fi
expect "retro: the header names the floor" "on evidence after 24h: JOHARNESS_RETRO_FLOOR_HOURS" "$out"
expect "dispatch: a stalled: park spawns the reviewer" \
  "retro DUE: spawn ONE retro reviewer (agent: sonnet) on /retro" \
  "$(re_run stall DISPATCH_FETCH=1 JOHARNESS_CONDUCT_HOURS=0 JOHARNESS_CLERK_HOURS=0 -- dispatch)"
expect "retro: FLOOR_HOURS=0 is clock only" "retro : not due — 30h since the ledger last landed (of 168h)" \
  "$(re_run stall JOHARNESS_RETRO_FLOOR_HOURS=0 -- retro)"
expect "retro: the clock still wins past it" "retro DUE: spawn ONE retro reviewer — 30h since the ledger last landed (>= 24h)" \
  "$(re_run stall JOHARNESS_RETRO_HOURS=24 -- retro)"
# The ledger logs the session, landed past the floor: its park fires no more.
re_repo logged 30 "| 2026-01-02 | m/stall | $(rt_url Stall4) | nothing |"
re_park logged m/stall stall "$(rt_url Stall4)" "\"${re_stall}\""
expect "retro: a park the ledger logs is no evidence" \
  "retro : not due — 30h since the ledger last landed (of 168h)" "$(re_run logged -- retro)"

re_repo young 2
re_park young m/stall stall "$(rt_url Stall2)" "\"${re_stall}\""
expect "retro: under the floor a stalled: park waits" "retro : not due — 2h since the ledger last landed (of 168h)" \
  "$(re_run young -- retro)"

re_repo resp 30
re_park resp m/resp resp "$(rt_url Resp1)" 'respawns: Respawned 2 times and still not done.'
expect "retro: a respawns: park past the floor is due" \
  "retro DUE: spawn ONE retro reviewer — m/resp is parked on a respawns: block, ahead of the cadence" \
  "$(re_run resp -- retro)"
# A reason only a human answers is no event, nor a park since answered.
re_repo human 30
re_park human m/money money "$(rt_url Money1)" 'money: stalled: needs a paid account'
expect "retro: a money: park is no event" "retro : not due — 30h" "$(re_run human -- retro)"

re_repo concern 30
printf '| 2026-01-15 | alpha | CONCERN | x |\n' >>"${TMP:?}/retroev-concern/docs/conduct-log.md"
git -C "${TMP:?}/retroev-concern" add -A && git -C "${TMP:?}/retroev-concern" commit -qm "audit rows"
git -C "${TMP:?}/retroev-concern" push -q origin main
# The audit ledger landed now; trace's 30h ago.
expect "retro: an untraced CONCERN past the floor is due, naming it" \
  "retro DUE: spawn ONE retro reviewer — an audit CONCERN is not yet traced (concern:2026-01-15:alpha), ahead of the cadence (>= 24h floor)" \
  "$(re_run concern -- retro)"

re_repo full 30
re_park full m/a a "$(rt_url FullA)" 'product: which reading?'
re_park full m/b b "$(rt_url FullB)" 'product: which reading?'
expect "retro: a sample short of full waits" "retro : not due — 30h" "$(re_run full JOHARNESS_RETRO_SAMPLE=3 -- retro)"
re_park full m/c c "$(rt_url FullC)" 'product: which reading?'
expect "retro: a full sample past the floor is due" \
  "retro DUE: spawn ONE retro reviewer — the sample is full (3 session(s), JOHARNESS_RETRO_SAMPLE=3), ahead of the cadence (>= 24h floor)" \
  "$(re_run full JOHARNESS_RETRO_SAMPLE=3 -- retro)"

re_repo audit 30
re_retire audit one
re_retire audit two
out="$(re_run audit -- retro --audit)"
expect "retro --audit: a sample short of full waits" "cadence   : not due — 30h since the ledger last landed (of 168h)" "$out"
expect "retro --audit: the header names the floor" "on evidence after 24h: JOHARNESS_RETRO_FLOOR_HOURS" "$out"
re_retire audit three
expect "retro --audit: a full sample past the floor is DUE" \
  "cadence   : DUE — the sample is full (3 retired branch(es), JOHARNESS_CONDUCT_SAMPLE=3), ahead of the cadence (>= 24h floor) — 30h since the ledger last landed (of 168h)" \
  "$(re_run audit -- retro --audit)"
expect "retro --audit: FLOOR_HOURS=0 is clock only" "cadence   : not due — 30h" \
  "$(re_run audit JOHARNESS_RETRO_FLOOR_HOURS=0 -- retro --audit)"
expect "dispatch: a full audit sample spawns the audit reviewer" \
  "retro audit DUE: spawn ONE retro reviewer (agent: sonnet) on /retro-audit" \
  "$(re_run audit DISPATCH_FETCH=1 JOHARNESS_CLERK_HOURS=0 -- dispatch)"
re_repo ayoung 2
re_retire ayoung one; re_retire ayoung two; re_retire ayoung three
expect "retro --audit: under the floor a full sample waits" "cadence   : not due — 2h" \
  "$(re_run ayoung -- retro --audit)"
# Fail closed: a read the early path needs that fails is UNREADABLE, never
# due and never a quiet not-due.
mkdir -p "${TMP:?}/retroev-showwrap" "${TMP:?}/retroev-logwrap"
cat >"${TMP:?}/retroev-showwrap/git" <<EOF2
#!/bin/sh
# git show only: a rev-parse that fails is a claim gone, skipped by design.
s=0
for a in "\$@"; do
  [ "\$a" = show ] && s=1
  case "\$a" in refs/remotes/origin/m/stall:*) [ "\$s" = 1 ] && exit 1 ;; esac
done
exec "$(type -P git)" "\$@"
EOF2
cat >"${TMP:?}/retroev-logwrap/git" <<EOF2
#!/bin/sh
for a in "\$@"; do [ "\$a" = '--diff-filter=D' ] && exit 1; done
exec "$(type -P git)" "\$@"
EOF2
chmod +x "${TMP:?}/retroev-showwrap/git" "${TMP:?}/retroev-logwrap/git"
re_repo unread 30
re_park unread m/stall stall "$(rt_url Stall3)" "\"${re_stall}\""
out="$(re_run unread PATH="${TMP:?}/retroev-showwrap:${PATH}" -- retro)"
expect "retro: a parked claim that cannot be read is UNREADABLE" "retro : UNREADABLE — " "$out"
refute "retro: and never due" "retro DUE" "$out"
out="$(re_run audit PATH="${TMP:?}/retroev-logwrap:${PATH}" -- retro --audit)"
expect "retro --audit: retires that cannot be read are UNREADABLE" "cadence   : UNREADABLE — " "$out"
refute "retro --audit: and never DUE" "cadence   : DUE" "$out"

# ci stage `retro reads`: a session row a branch adds to the ledger says how
# much of the transcript was read (retro.md §4). gx's 2026-11-16 retro read
# one page of 30 events per session and logged three rows `nothing`.
rr_work="${TMP}/retroreads"
rr_origin="${TMP}/retroreads.git"
git init -q --bare "$rr_origin"
mkdir -p "${rr_work}/.agents/harness" "${rr_work}/.agents/env/none" "${rr_work}/docs"
cp "${ROOT}/joharness.sh" "${rr_work}/joharness.sh"
printf '#!/usr/bin/env bash\nprintf "1 passed, 0 failed\\n"\nexit 0\n' >"${rr_work}/.agents/harness/selftest.sh"
chmod +x "${rr_work}/.agents/harness/selftest.sh" "${rr_work}/joharness.sh"
printf '# none\n' >"${rr_work}/.agents/env/none/AGENTS.md"
printf 'JOHARNESS_ENV=none\n' >"${rr_work}/joharness.conf"
printf '# Retro log\n\n| date | stem | session | outcome |\n|------|--------|---------|---------|\n| 2026-01-01 | old | %s | nothing |\n' \
  "$(rt_url Old1)" >"${rr_work}/docs/retro-log.md"
git init -q "$rr_work"
git -C "$rr_work" symbolic-ref HEAD refs/heads/main
commit_all "$rr_work" "scratch harness"
git -C "$rr_work" remote add origin "$rr_origin"
git -C "$rr_work" push -qu origin main
rr() { CLAUDE_PROJECT_DIR="$rr_work" JOHARNESS_CONF="${rr_work}/joharness.conf" \
  GITHUB_ACTIONS='' "$@" "${rr_work}/joharness.sh" ci -v 2>&1 | sed -n '/== retro reads/,/^$/p'; }
git -C "$rr_work" checkout -qb retro-2026-01-02-0000
out="$(rr)"
expect "retro reads: an inherited row binds nobody" \
  "no session row added to docs/retro-log.md on this branch" "$out"
printf '| 2026-01-02 | short | %s | nothing |\n| 2026-01-02 | page | %s | nothing (read 30) |\n' \
  "$(rt_url Short2)" "$(rt_url Page3)" >>"${rr_work}/docs/retro-log.md"
out="$(rr)"
expect "retro reads: a row with no read count reds" "$(rt_url Short2)" "$out"
expect "retro reads: one page under the cap reds" "$(rt_url Page3)" "$out"
expect "retro reads: says how many" "2 row(s) in docs/retro-log.md without a full read" "$out"
refute "retro reads: the row main carries is not this branch's" "$(rt_url Old1)" "$out"
git -C "$rr_work" checkout -q -- docs/retro-log.md
printf '| 2026-01-02 | pipe | %s | rule broken: a \\| b; mechanism? (read 200) |\n' \
  "$(rt_url Pipe7)" >>"${rr_work}/docs/retro-log.md"
printf '| 2026-01-02 | full | %s | refs: #1 (read 200) |\n| 2026-01-02 | brief | %s | nothing (read 47, start) |\n| 2026-01-02 | gone | %s | nothing, no transcript: refused |\n| 2026-01-02 | stem | concern:2026-01-01:stem | nothing |\n' \
  "$(rt_url Full4)" "$(rt_url Brief5)" "$(rt_url Gone6)" >>"${rr_work}/docs/retro-log.md"
out="$(rr)"
expect "retro reads: the cap, a reached start, an unreadable note and a CONCERN pass" \
  "every added session row says how much of its transcript was read" "$out"
out="$(rr env JOHARNESS_RETRO_EVENTS=300)"
expect "retro reads: the cap is the knob, not a constant" "$(rt_url Full4)" "$out"
refute "retro reads: a reached start passes under any cap" "$(rt_url Brief5)" "$out"
git -C "$rr_work" checkout -q -- docs/retro-log.md
sed -i.bak 's/| nothing |$/| nothing, typo fixed |/' "${rr_work}/docs/retro-log.md" && rm -f "${rr_work}/docs/retro-log.md.bak"
printf '| 2026-01-02 | blank |  | nothing |\n| 2026-01-02 | wide | %s | nothing (read 99999999999999999999999) |\n' \
  "$(rt_url Wide8)" >>"${rr_work}/docs/retro-log.md"
out="$(rr)"
refute "retro reads: an earlier row edited on the branch is not its read" "$(rt_url Old1)" "$out"
expect "retro reads: an empty session cell is no exemption" "1 row(s) in docs/retro-log.md without a full read" "$out"
refute "retro reads: a count wider than the cap passes" "$(rt_url Wide8)" "$out"
# Cells holding a bidi byte print as `?` (issue #1056).
_rb=$'\342\200\256'
git -C "$rr_work" checkout -q -- docs/retro-log.md
printf '| 2026-01-02 | bidi | se%sss | no%sthing |\n' "$_rb" "$_rb" >>"${rr_work}/docs/retro-log.md"
out="$(rr)"
expect "retro reads: a bidi session cell shows '?'" "se?ss" "$out"
expect "retro reads: a bidi outcome cell shows '?'" "no?thing" "$out"
refute "retro reads: no bidi bytes" "$_rb" "$out"
git -C "$rr_work" checkout -q -- docs/retro-log.md

# Audit records the session's cost (plan audit-records-session-cost): a
# `cost` ledger column, summed by the tally and per plan tier; each sample
# line names the session of the stem's workstream file at its retire.
ac_work="${TMP}/auditcost"
ac_origin="${TMP}/auditcost.git"
git init -q --bare "$ac_origin"
git init -q "$ac_work"
git -C "$ac_work" symbolic-ref HEAD refs/heads/main
mkdir -p "${ac_work}/docs/handover" "${ac_work}/docs/plans" "${ac_work}/.agents/harness" \
  "${ac_work}/.agents/env/none" "${ac_work}/.claude/commands"
cp "${ROOT}/joharness.sh" "${ac_work}/joharness.sh"
cp "${ROOT}/.agents/harness/queue-context.sh" \
   "${ROOT}/.agents/harness/handover-context.sh" "${ac_work}/.agents/harness/"
printf '# none\n' >"${ac_work}/.agents/env/none/AGENTS.md"
printf 'JOHARNESS_ENV=none\n' >"${ac_work}/joharness.conf"
printf '# audit\n' >"${ac_work}/.claude/commands/retro-audit.md"
printf -- '---\nplan: alpha\nagent: sonnet\n---\n' >"${ac_work}/docs/plans/alpha.md"
ac_commit() {
  git -C "$ac_work" add -A
  git -C "$ac_work" commit -qm "$1"
}
# <stem> <session or ''> — claimed, then retired.
ac_retire() {
  if [ -n "$2" ]; then s="session: $2"; else s=""; fi
  printf -- '---\nworkstream: %s\nstatus: in-progress\nplan: %s\n%s\n---\n' "$1" "$1" "$s" \
    >"${ac_work}/docs/handover/${1}.md"
  ac_commit "claim $1"
  git -C "$ac_work" rm -q "docs/handover/${1}.md"
  mkdir -p "${ac_work}/docs/handover"
  ac_commit "retire $1"
}
ac_commit base
git -C "$ac_work" remote add origin "$ac_origin"
git -C "$ac_work" push -qu origin main
ac_retire alpha "$(rt_url Alpha1)"
ac_ledger() { # <header cells after stem, with cost?> — writes the ledger
  if [ "$1" = cost ]; then
    printf '# Conduct log\n\n| date | stem | C1 | C2 | note | cost |\n|------|------|----|----|------|------|\n'
  else
    printf '# Conduct log\n\n| date | stem | C1 | C2 | note |\n|------|------|----|----|------|\n'
  fi >"${ac_work}/docs/conduct-log.md"
  printf '| 2026-01-10 | alpha | FINE | - | - | 1.50 |\n| 2026-01-10 | gamma | CONCERN | FINE | x | 2.25 |\n| 2026-01-10 | delta | FINE | - | - | - |\n| 2026-01-10 | eps | FINE | - | - |\n' \
    >>"${ac_work}/docs/conduct-log.md"
  [ "$1" = cost ] || sed -i.bak 's/ | [-0-9.]* |$/ |/' "${ac_work}/docs/conduct-log.md"
  rm -f "${ac_work}/docs/conduct-log.md.bak"
}
act() { ( cd "$ac_work" && env JOHARNESS_CONF="${ac_work}/joharness.conf" ./joharness.sh retro --audit 2>&1 ); }
ac_ledger nocost
ac_commit "ledger, no cost column"
git -C "$ac_work" push -q origin main
out_nc="$(act)"
expect "audit cost: a ledger with no cost column sums nothing" \
  "cost      : 0.00 USD over 0 row(s) with a cost; 4 without" "$out_nc"
ac_ledger cost
ac_commit "ledger with cost"
ac_retire sess "https://claude.ai/code/session_Sess9"
ac_retire nosess ''
git -C "$ac_work" push -q origin main
out="$(act)"
expect "audit cost: two numbers sum, a dash and a missing cell do not" \
  "cost      : 3.75 USD over 2 row(s) with a cost; 2 without" "$out"
expect "audit cost: the cost splits by the plan's tier" "sonnet 1.50" "$out"
expect "audit cost: a stem with no plan sums under none" "none 2.25" "$out"
expect "audit cost: a sample line names the session" \
  "sess session https://claude.ai/code/session_Sess9" "$out"
expect "audit cost: a stem with no session reads session none" "nosess session none" "$out"
if [ "$(printf '%s\n' "$out_nc" | grep '^tally     :\|^            C[0-9]')" = \
     "$(printf '%s\n' "$out" | grep '^tally     :\|^            C[0-9]')" ]; then
  pass "audit cost: the C1/C2 tally lines are the same with and without the column"
else
  fail "audit cost: the C1/C2 tally lines are the same with and without the column"
  printf '%s\n%s\n' "$(printf '%s\n' "$out_nc" | grep '^tally     :\|^            C[0-9]')" "$(printf '%s\n' "$out" | grep '^tally     :\|^            C[0-9]')"
fi
printf '| 2026-01-11 | zeta | FINE | - | - | abc |\n| 2026-01-11 | eta | FINE | - | x \\| y | 4.00 |\n' >>"${ac_work}/docs/conduct-log.md"
ac_commit "bad cost"
git -C "$ac_work" push -q origin main
expect "audit cost: a value that is no number is not summed, and an escaped pipe in a note keeps its cost" \
  "cost      : 7.75 USD over 3 row(s) with a cost; 3 without" "$(act)"

# A non-ASCII stem is a candidate of both readers, and reads back from a
# ledger row (issue 1053). The ledger branch is cut before the retire, so the
# window still reaches it.
na="${TMP}/nawork"
git init -q --bare "${TMP}/naorigin.git"
git init -q "$na"
git -C "$na" symbolic-ref HEAD refs/heads/main
mkdir -p "${na}/.agents/harness" "${na}/.agents/env/none" "${na}/.claude/commands" \
  "${na}/docs/handover" "${na}/docs/plans"
cp "${ROOT}/joharness.sh" "${na}/joharness.sh"
printf '# none\n' >"${na}/.agents/env/none/AGENTS.md"
printf '# audit\n' >"${na}/.claude/commands/retro-audit.md"
printf '# retro\n' >"${na}/.claude/commands/retro.md"
printf 'JOHARNESS_ENV=none\n' >"${na}/joharness.conf"
printf -- '---\nplan: café\nagent: sonnet\n---\n' >"${na}/docs/plans/café.md"
commit_all "$na" "base"
git -C "$na" remote add origin "${TMP}/naorigin.git"
git -C "$na" push -qu origin main
git -C "$na" branch retro-audit-ledger
mkdir -p "${na}/docs/handover"
printf -- '---\nworkstream: café\nstatus: blocked\nbranch: main\nplan: café\nsession: https://claude.ai/code/session_Cafe1\n---\n' \
  >"${na}/docs/handover/café.md"
commit_all "$na" "claim"
git -C "$na" rm -q docs/handover/café.md
git -C "$na" commit -qm "retire"
git -C "$na" push -q origin main
narun() { ( cd "$na" && env JOHARNESS_CONF="${na}/joharness.conf" ./joharness.sh retro "$@" 2>&1 ); }
expect "retro --audit: a retired non-ASCII workstream is a candidate" \
  "café session https://claude.ai/code/session_Cafe1" "$(narun --audit)"
expect "retro: and a blocked one is in the trace sample" ":docs/handover/café.md" "$(narun)"
git -C "$na" checkout -q retro-audit-ledger
mkdir -p "${na}/docs"
printf '| date | stem | C1 | cost |\n|------|------|----|------|\n| 2026-01-15 | café | CONCERN | 1.00 |\n' \
  >"${na}/docs/conduct-log.md"
commit_all "$na" "ledger"
git -C "$na" checkout -q main
git -C "$na" merge -q --no-ff -m "merge ledger" retro-audit-ledger
git -C "$na" push -q origin main
out="$(narun --audit)"
refute "retro --audit: and is none once the ledger names it" "café session" "$out"
expect "retro --audit: its cost counts under the plan's agent" "sonnet 1.00" "$out"
expect "retro: its CONCERN is read from that row" "concern   : café " "$(narun)"

# A bidi override in a stem is admitted as high bytes and shown as `?`.
na_bidi="a"$'\342\200\256'"b"
mkdir -p "${na}/docs/handover"
printf -- '---\nworkstream: x\nstatus: blocked\nbranch: main\nsession: https://claude.ai/code/session_Bidi2\n---\n' \
  >"${na}/docs/handover/${na_bidi}.md"
commit_all "$na" "claim bidi"
git -C "$na" rm -q "docs/handover/${na_bidi}.md"
git -C "$na" commit -qm "retire bidi"
git -C "$na" push -q origin main
out="$(narun --audit)"
expect "retro --audit: a bidi stem prints as ?" "a?b session" "$out"
refute "retro --audit: and no such bytes" $'\342\200\256' "$out"
out="$(narun)"
expect "retro: and in the trace sample" ":docs/handover/a?b.md" "$out"
refute "retro: with no such bytes" $'\342\200\256' "$out"
printf '| 2026-01-14 | %s | CONCERN | - |\n' "$na_bidi" >>"${na}/docs/conduct-log.md"
commit_all "$na" "an older concern"
git -C "$na" push -q origin main
out="$(narun)"
expect "retro: an older CONCERN on it prints as ?" "concern   : a?b " "$out"
refute "retro: the concern line carries no such bytes" $'\342\200\256' "$out"
