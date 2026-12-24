# selftest-shards — one selftest topic, sourced by ../selftest.sh in the order
# that file lists.
#
# Not runnable alone and not meant to be: the runner defines the assertion
# helpers, the counters and the shared fixtures, and sourcing is inlining.
#
# The runner itself, on topics of its own: selftest_shards and
# selftest_report over a scratch topic directory, in parallel and serially.
# A parallel run must say what a serial one says, in the same order: the
# failing topic's FAIL line under that topic, the counts summed, a non-zero
# exit; a chain sees what its earlier member built; a unit that dies is a
# FAIL, never a missing count.
#
# shellcheck shell=bash disable=SC2154,SC2016,SC2034

step "selftest runner: parallel shards"

st_dir="${TMP}/shards-fixture"
mkdir -p "${st_dir}/topics"
printf 'step st-a\npass "st-a asks"\n' >"${st_dir}/topics/st-a.sh"
printf 'step st-b\nfail "st-b planted failure"\n' >"${st_dir}/topics/st-b.sh"
printf 'step st-c\npass "st-c asks"\n' >"${st_dir}/topics/st-c.sh"
# st-e reads a variable and a function st-d left: a chain.
printf 'step st-d\nst_shared="built by st-d"\nst_said() { printf "%%s" "$st_shared"; }\npass "st-d builds"\n' \
  >"${st_dir}/topics/st-d.sh"
printf 'step st-e\nif [ "$(st_said)" = "built by st-d" ]; then pass "st-e reads st-d"; else fail "st-e reads st-d"; fi\n' \
  >"${st_dir}/topics/st-e.sh"
printf 'step st-x\npass "st-x before it dies"\nexit 3\n' >"${st_dir}/topics/st-x.sh"
printf 'step st-z\nsleep 6\npass "st-z woke"\n' >"${st_dir}/topics/st-z.sh"

st_run() { # <jobs> <run dir> <topic>... — the runner over the fixture topics
  local jobs="$1" run="$2"
  shift 2
  mkdir -p "$run"
  (
    SELFTEST_TOPICS=("$@")
    SELFTEST_CHAINS=("st-d st-e")
    [ -z "${st_firsts+x}" ] || read -r -a SELFTEST_FIRST <<<"$st_firsts"
    selftest_topics_dir="${st_dir}/topics"
    selftest_unit_seconds="${st_secs:-1800}"
    PASS=0 FAIL=0 SKIP=0
    selftest_shards "$jobs" "$run"
    selftest_report "$run"
  ) 2>&1
}

st_par="$(st_run 3 "${st_dir}/par" st-a st-d st-b st-c st-e)"; st_rc=$?
if [ "$st_rc" -ne 0 ]; then
  pass "a parallel run with one failing topic exits non-zero"
else
  fail "a parallel run with one failing topic exits non-zero"
fi
expect "the counts are summed across workers" "4 passed, 1 failed" "$st_par"
st_block="$(sed -n '/^FAIL lines by topic:/,/^$/p' <<<"$st_par")"
if [ "$st_block" = "$(printf 'FAIL lines by topic:\nst-b\n  FAIL st-b planted failure')" ]; then
  pass "the failing topic's FAIL line is grouped under that topic, alone"
else
  fail "the failing topic's FAIL line is grouped under that topic, alone"
  printf '%s\n' "$(indent "$st_par")"
fi
if [ "$(grep -c '^  FAIL ' <<<"$st_par")" -eq 2 ]; then
  pass "and it is the only FAIL line (once in place, once grouped)"
else
  fail "and it is the only FAIL line (once in place, once grouped)"
  printf '%s\n' "$(indent "$st_par")"
fi
expect "a chain member reads what the earlier one built" "PASS st-e reads st-d" "$st_par"
if [ "$(grep -n '^== st-' <<<"$st_par" | cut -d' ' -f2 | tr '\n' ' ')" = "st-a st-d st-b st-c st-e " ]; then
  pass "topics print in list order, a chain's members at their own places"
else
  fail "topics print in list order, a chain's members at their own places"
  printf '%s\n' "$(indent "$st_par")"
fi

st_ser="$(st_run 1 "${st_dir}/ser" st-a st-d st-b st-c st-e)"
if [ "$st_ser" = "$st_par" ]; then
  pass "one worker prints exactly what three print"
else
  fail "one worker prints exactly what three print"
  printf '%s\n' "$(indent "$st_ser")"
fi

st_die="$(st_run 2 "${st_dir}/die" st-a st-x st-c)"; st_rc=$?
if [ "$st_rc" -ne 0 ]; then
  pass "a unit that dies fails the run"
else
  fail "a unit that dies fails the run"
fi
expect "and is a FAIL naming its exit and its topics" \
  "FAIL unit ended without its counts (exit 3): st-x" "$st_die"
expect "while the units beside it still count" "2 passed, 1 failed" "$st_die"

# A unit that never ends is a FAIL once it runs past the bound, and the run
# ends instead of waiting on it.
st_hang="$(st_secs=1 st_run 2 "${st_dir}/hang" st-a st-z)"; st_rc=$?
if [ "$st_rc" -ne 0 ]; then
  pass "a unit past its time bound fails the run"
else
  fail "a unit past its time bound fails the run"
fi
expect "and is a FAIL saying it timed out" \
  "FAIL unit ended without its counts (timed out after 1s; workers stopped): st-z" "$st_hang"
refute "and its late pass never counts" "PASS st-z woke" "$st_hang"

# A knob a topic unsets at top level once protected every topic after it in
# one shell; in a unit it protects that unit only. So the runner unsets it.
st_runner_unset="$(sed -n '/^unset JOHARNESS_ENV /,/[^\\]$/p' "${ROOT}/.agents/harness/selftest.sh")"
st_missing=""
while IFS= read -r st_name; do
  [ -n "$st_name" ] || continue
  grep -qw -- "$st_name" <<<"$st_runner_unset" || st_missing="${st_missing} ${st_name}"
done <<<"$(grep -h '^unset ' "${ROOT}"/.agents/harness/selftest/*.sh | tr ' ' '\n' | grep -v '^unset$')"
if [ -z "$st_missing" ]; then
  pass "every name a topic unsets at top level, the runner unsets for all"
else
  fail "every name a topic unsets at top level, the runner unsets for all:${st_missing}"
fi

# The claim order: a unit whose first topic SELFTEST_FIRST names is claimed
# before the rest, and the printed order does not move.
for st_m in m1 m2 m3; do
  printf 'step st-%s\necho st-%s >>"$st_mark"\npass "st-%s asks"\n' "$st_m" "$st_m" "$st_m" \
    >"${st_dir}/topics/st-${st_m}.sh"
done
st_mark="${st_dir}/order"
: >"$st_mark"
st_first="$(st_mark="$st_mark" st_firsts=st-m3 st_run 1 "${st_dir}/first" st-m1 st-m2 st-m3)"
if [ "$(tr '\n' ' ' <"$st_mark")" = "st-m3 st-m1 st-m2 " ]; then
  pass "a unit SELFTEST_FIRST names is claimed before the rest, both groups in list order"
else
  fail "a unit SELFTEST_FIRST names is claimed before the rest, both groups in list order: $(tr '\n' ' ' <"$st_mark")"
fi
if [ "$(grep -n '^== st-' <<<"$st_first" | cut -d' ' -f2 | tr '\n' ' ')" = "st-m1 st-m2 st-m3 " ]; then
  pass "and the output still prints in list order"
else
  fail "and the output still prints in list order"
  printf '%s\n' "$(indent "$st_first")"
fi
: >"$st_mark"
st_mark="$st_mark" st_run 1 "${st_dir}/nofirst" st-m1 st-m2 st-m3 >/dev/null
if [ "$(tr '\n' ' ' <"$st_mark")" = "st-m1 st-m2 st-m3 " ]; then
  pass "with no SELFTEST_FIRST name in the run, the claim order is the list's"
else
  fail "with no SELFTEST_FIRST name in the run, the claim order is the list's"
fi

# The two FATAL halves, over the runner's own check.
st_bad="$(SELFTEST_TOPICS=(a b c) SELFTEST_CHAINS=("a b") SELFTEST_FIRST=(zz); selftest_first_problems)"
expect "a SELFTEST_FIRST name not in the list is a problem" "first name not listed: zz" "$st_bad"
st_bad="$(SELFTEST_TOPICS=(a b c) SELFTEST_CHAINS=("a b") SELFTEST_FIRST=(b); selftest_first_problems)"
expect "a name that is not the first topic of its unit is a problem" \
  "first name not the first topic of its unit: b" "$st_bad"
st_bad="$(SELFTEST_TOPICS=(a b c) SELFTEST_CHAINS=("a b") SELFTEST_FIRST=(a c); selftest_first_problems)"
if [ -z "$st_bad" ]; then
  pass "first topics of units, chain or alone, are no problem"
else
  fail "first topics of units, chain or alone, are no problem"
fi
# A list larger than the 64 KB pipe buffer of a 4 KB-page host (200 names of
# 1000 characters, ~200 KB): a pipe into grep -q fails every time there, where
# a short list fails only now and then. Few long names, not many short ones:
# selftest_units is quadratic in their count.
st_pad="$(printf '%1000s' '' | tr ' ' x)"
st_big=(a b)
for ((st_i = 0; st_i < 200; st_i++)); do
  st_big+=("${st_pad}${st_i}")
done
st_bad="$(SELFTEST_TOPICS=("${st_big[@]}") SELFTEST_CHAINS=("a b") SELFTEST_FIRST=(b); selftest_first_problems)"
st_want="first name not the first topic of its unit: b"
if [ "$st_bad" = "$st_want" ]; then
  pass "a long topic list is checked whole, and b is named once"
else
  fail "a long topic list is checked whole, and b is named once (output not the one line expected; not printed, it is large)"
fi

# A unit started twice runs once (#863): the second start finds the shard
# directory taken and touches none of the unit's files. Both starts are made
# here, one after the other, so the case needs no timing.
st_dbl="${st_dir}/double"
mkdir -p "$st_dbl"
printf 'step st-q\necho ran >>"$st_mark"\npass "st-q asks"\n' >"${st_dir}/topics/st-q.sh"
: >"${st_dir}/dmark"
(
  selftest_topics_dir="${st_dir}/topics"
  st_mark="${st_dir}/dmark"
  PASS=0 FAIL=0 SKIP=0
  selftest_unit 0 "$st_dbl" st-q
  cp "${st_dbl}/st-q.out" "${st_dbl}/first.out"
  printf 'sentinel\n' >>"${st_dbl}/st-q.out"
  selftest_unit 0 "$st_dbl" st-q
  printf '%s\n' "$?" >"${st_dbl}/second.rc"
  cp "${st_dbl}/u0.done" "${st_dbl}/done.after" 2>/dev/null
  selftest_unit 1 "${st_dbl}/nonexistent/x" st-q 2>/dev/null
  printf '%s\n' "$?" >"${st_dbl}/nodir.rc"
) >/dev/null 2>&1
if [ "$(cat "${st_dbl}/second.rc" 2>/dev/null)" = 0 ] &&
   cmp -s "${st_dbl}/u0.done" "${st_dbl}/done.after"; then
  pass "and it returns 0 with the first's done file as it was"
else
  fail "and it returns 0 with the first's done file as it was"
fi
if [ "$(cat "${st_dbl}/nodir.rc" 2>/dev/null)" = 1 ]; then
  pass "a shard directory that cannot be made is not read as taken"
else
  fail "a shard directory that cannot be made is not read as taken"
fi
if [ "$(wc -l <"${st_dir}/dmark")" -eq 1 ]; then
  pass "a unit started twice in one shard runs its topics once"
else
  fail "a unit started twice in one shard runs its topics once: $(wc -l <"${st_dir}/dmark") runs"
fi
if grep -q sentinel "${st_dbl}/st-q.out" 2>/dev/null; then
  pass "and the second start leaves the first's topic output untouched"
else
  fail "and the second start leaves the first's topic output untouched"
fi

# The fixture gate (#1002): a fixture command that fails outside an assertion
# is a FAIL naming its topic, though every case in the topic passes.
st_gate() { # <topic> <label> <text the FAIL line holds>
  local out rc
  # Not `|| rc=$?`: bash would exempt the whole nested run from the trap.
  out="$(st_run 1 "${st_dir}/gate-$1" st-a "$1")"; rc=$?
  if [ "$rc" -ne 0 ]; then pass "$2: the run is red"
  else fail "$2: the run is red"; fi
  out="$(sed -n '/^FAIL lines by topic:/,/^$/p' <<<"$out")"
  if [ "$(sed -n 2p <<<"$out")" = "$1" ] && [ "$(wc -l <<<"$out")" -eq 3 ]; then
    pass "$2: one FAIL line, under its topic"
  else
    fail "$2: one FAIL line, under its topic"
    printf '%s\n' "$(indent "$out")"
  fi
  expect "$2: and it names the command" "$3" "$out"
}
cat >"${st_dir}/topics/st-redir.sh" <<'EOT'
step st-redir
printf 'x\n' >"${TMP}/missing/file"
pass "st-redir asks"
EOT
st_gate st-redir "a printf into a missing directory" "at st-redir.sh:2: printf 'x"
cat >"${st_dir}/topics/st-gitrm.sh" <<'EOT'
step st-gitrm
git init -q "${TMP}/r"
git -C "${TMP}/r" rm -q no-such-file
pass "st-gitrm asks"
EOT
st_gate st-gitrm "a git rm of a path that is not there" \
  '(exit 128) at st-gitrm.sh:3: git -C "${TMP}/r" rm -q no-such-file'
# Prints nothing, and stands in a function whose output is thrown away.
cat >"${st_dir}/topics/st-quiet.sh" <<'EOT'
step st-quiet
st_q() { cp "${TMP}/none" "${TMP}/copy" 2>/dev/null; echo built; }
st_q >/dev/null
pass "st-quiet asks"
EOT
st_gate st-quiet "a silent failure in a redirected function" "at st-quiet.sh:2: cp"
# An assignment is exempt; a command behind an assignment prefix is not.
cat >"${st_dir}/topics/st-prefix.sh" <<'EOT'
step st-prefix
A="$(printf '%s' "x y")" B='c d' cp "${TMP}/none" "${TMP}/copy" 2>/dev/null
pass "st-prefix asks"
EOT
st_gate st-prefix "a failing command behind an assignment prefix" "at st-prefix.sh:2: A="
# Bash still names the assignment above when a redirect on { } fails.
cat >"${st_dir}/topics/st-brace.sh" <<'EOT'
step st-brace
st_v="$(printf x)"
{ printf '%s\n' "$st_v"; } >"${TMP}/missing/file"
pass "st-brace asks"
EOT
st_gate st-brace "a redirect on a group, after an assignment" "missing/file: No such file"
# Output with no newline puts bash's error line in the middle of one.
cat >"${st_dir}/topics/st-partial.sh" <<'EOT'
step st-partial
printf 'partial'
st_v="$(printf x)"
{ printf '%s\n' "$st_v"; } >"${TMP}/missing/file"
printf '\n'
pass "st-partial asks"
EOT
st_gate st-partial "a redirect on a group, after output with no newline" "missing/file: No such file"
# A lone apostrophe in a heredoc body inside $( ) opens no quote.
cat >"${st_dir}/topics/st-heredoc.sh" <<'EOT'
step st-heredoc
A="$(cat <<X
it's
X
)" cp "${TMP}/none" "${TMP}/copy" 2>/dev/null
pass "st-heredoc asks"
EOT
st_gate st-heredoc "a failing command behind a heredoc's apostrophe" "at st-heredoc.sh:"
cat >"${st_dir}/topics/st-parse.sh" <<'EOT'
step st-parse
pass "st-parse asks"
if true; then
EOT
st_gate st-parse "a topic that does not parse" "syntax error"

# The gate's other side: a command meant to fail, spelled so, is no failure.
# Green with no gate at all, so it proves nothing without the cases above.
cat >"${st_dir}/topics/st-meant.sh" <<'EOT'
step st-meant
if cp "${TMP}/none" "${TMP}/copy" 2>/dev/null; then fail "st-meant if"; else pass "st-meant if"; fi
st_out="$(cp "${TMP}/none" "${TMP}/copy" 2>&1)"; st_c=$?
expect "st-meant captured" "none" "$st_out"
expect "st-meant in the argument" "none" "$(cp "${TMP}/none" "${TMP}/copy" 2>&1)"
st_c=0
cp "${TMP}/none" "${TMP}/copy" 2>/dev/null || st_c=$?
if [ "$st_c" -ne 0 ]; then pass "st-meant status"; else fail "st-meant status"; fi
st_a="$(printf '%s' "a) \"b\"")" st_b="$(false "c d")"
st_a=`false "e f"`
EOT
# A `case` pattern's `)` closes no $( ): the assignment is still one.
cat >>"${st_dir}/topics/st-meant.sh" <<'EOT'
st_a=$(case x in x) false ;; esac)
EOT
st_meant="$(st_run 1 "${st_dir}/meant" st-meant)"; st_rc=$?
if [ "$st_rc" -eq 0 ]; then
  pass "a command in an if, captured, or with its status read is no failed fixture"
else
  fail "a command in an if, captured, or with its status read is no failed fixture"
  printf '%s\n' "$(indent "$st_meant")"
fi
expect "and every case of that topic counts" "4 passed, 0 failed" "$st_meant"
# The word scanner behind the exemption, on each shape a quote can hide.
st_scan() { # <y|n> <command>: is it assignments only
  local got=n
  if selftest_only_assigns "$2"; then got=y; fi
  if [ "$got" = "$1" ]; then pass "assignments only ($1): $2"
  else fail "assignments only (wanted $1): $2"; fi
}
st_scan y 'a="$(x "b c" (d) '"')'"')"'
st_scan y "a='x y' b=\"\$(false)\""
st_scan y "b=\"\$(false)\"'x y'"
st_scan y 'a[1]+="${b:-"x y"}$(q \" z)"'
st_scan y 'a=`false "e f"` c="`g h`"'
st_scan y 'a=(b "$(c d)")'
st_scan n "SEP='\`' cp a b"
st_scan n "a='\"' cp a b"
st_scan n "MSG='fix(partial' git commit -qm x"
st_scan n "A='x y' B=\"@\${n} +0\" git commit"
st_scan n 'a="$(x "b c")" cp a b'
st_scan n 'cp a=b c'
st_scan y $'a=$(case x in \n    x)\n        false\n    ;;\nesac)'
st_scan y $'a=$(case x in \n    x | y)\n        case y in \n            y)\n                false\n            ;;\n        esac\n    ;;\nesac; false)'
st_scan n 'a="$(echo case)" cp a b'
st_scan y $'a="$(cat <<\'E F\' |\nit\'s )\nE F\n  cat)"'
st_scan n $'a="$(cat <<X\nit\'s\nX\n)" cp a b'
st_scan y 'a=$((1<<2))'
st_scan n 'a=$((1<<2)) cp a b'
# A shift read as a heredoc would skip to the line `n`, past the quote's open.
st_scan y $'a=$(echo $((1<<n))\necho "\nn\n")'
# `$( (` is a subshell, not arithmetic: its heredoc is still read.
st_scan y $'a=$( (cat <<X\nit\'s\nX\n) | grep zz)'
# Left open at the end of the word: a misread, so a command.
st_scan n 'a="$(echo { case)" cp a b'
st_scan n $'a="`cat <<-X\n\tit\'s\n\tX\n`" cp a b'

# The runner's own cases and shared fixtures, outside any unit: the runner's
# head and report as they stand, the middle cut out, a failure planted on the
# line before the gate goes off.
st_self="${ROOT}/.agents/harness/selftest.sh"
{
  sed '/^step "structure: /,$d' "$st_self"
  printf 'pass "st-inline asks"\nprintf x >"${TMP}/missing/file"\n'
  sed -n '/^trap - ERR$/,/^SELFTEST_INLINE_FAILS=""$/p' "$st_self"
  printf 'false\nSELFTEST_TOPICS=(st-none)\n'
  sed -n '/^selftest_report() {/,/^}/p' "$st_self"
  printf 'selftest_report "$selftest_out"\n'
} >"${st_dir}/inline.sh"
st_inline="$(bash "${st_dir}/inline.sh" 2>&1)"; st_rc=$?
if [ "$st_rc" -ne 0 ]; then pass "a failed fixture command in the runner itself fails the run"
else fail "a failed fixture command in the runner itself fails the run"; fi
expect "and is the one failure" "1 passed, 1 failed" "$st_inline"
st_block="$(sed -n '/^FAIL lines by topic:/,/^$/p' <<<"$st_inline")"
if [ "$(sed -n 2p <<<"$st_block")" = selftest.sh ]; then
  pass "and is grouped under selftest.sh"
else
  fail "and is grouped under selftest.sh"
  printf '%s\n' "$(indent "$st_inline")"
fi
expect "and names the command" 'printf x > "${TMP}/missing/file"' "$st_block"
# Where the gate goes off: below the last shared fixture, just above the topics.
if [ "$(sed -n '/^trap - ERR$/,/^# --- topics ---/p' "$st_self" | wc -l)" -eq 5 ]; then
  pass "the gate stays on through the shared fixtures, off just above the topics"
else
  fail "the gate stays on through the shared fixtures, off just above the topics"
fi
