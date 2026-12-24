# printf into grep -q — one selftest topic, sourced by ../selftest.sh in the
# order that file lists.
#
# Not runnable alone and not meant to be: the runner defines the
# assertion helpers, the counters and the shared fixtures, and sourcing
# is inlining.
# shellcheck shell=bash

# --- printf into grep -q: a match must never read as "not found" ------------
# `grep -q` exits at its match. A printf still writing then dies on SIGPIPE,
# and pipefail reports that 141 for the whole pipeline: true reads as false
# (#994, #1007). The form is a here-string, or a captured [ -n "$(…)" ] for a
# filter in the middle.
step "printf into grep -q"

# <file>: each statement that pipes a printf into grep -q, as `line: text`.
# A statement is a line and the lines its trailing `|` or `\` carries it to;
# comment and blank lines neither start a statement nor end one.
printf_grep_q_sites() {
  awk '
    function judge() {
      if (stmt ~ /printf .*[^|][|]&?[[:space:]]*([[:alpha:]_]+=[^[:space:]]*[[:space:]]+|command[[:space:]]+)*[ef]?grep([[:space:]]+[^|;&<>()]*)?[[:space:]](-[[:alnum:]]*q|--quiet|--silent)/)
        printf "%d: %s\n", start, stmt
      stmt = ""
    }
    /^[[:space:]]*(#.*)?$/ { next }
    {
      if (stmt == "") start = NR
      line = $0
      more = 0
      sub(/[|][[:space:]]+#[^\042\047]*$/, "|", line)
      if (line ~ /\\$/) { sub(/\\$/, "", line); more = 1 }
      else if (line ~ /[|][[:space:]]*$/) more = 1
      stmt = stmt line
      if (!more) judge()
    }
    END { judge() }
  ' "$1"
}

pgq_found="$(printf_grep_q_sites "${ROOT}/joharness.sh")"
if [ -z "$pgq_found" ]; then
  pass "joharness.sh pipes no printf into grep -q"
else
  fail "joharness.sh pipes no printf into grep -q"
  indent "$pgq_found"
fi

# The finder itself: a finder that matches nothing would pass the case above
# for ever. One planted statement each: a shape that stood here, or one that
# would slip back past a narrower match.
pgq_fix="${TMP}/printf-grep-q.fixture"
pgq_case() {
  printf '%s\n' "${@:2}" >"$pgq_fix"
  if [ -n "$(printf_grep_q_sites "$pgq_fix")" ]; then
    pass "finds $1"
  else
    fail "finds $1"
    indent "$(cat "$pgq_fix")"
  fi
}
pgq_case "a one-line site" \
  "  printf '%s\\n' \"\$rows\" | grep -q '^NOROWS\$' && return"
pgq_case "a negated site with no newline" \
  "  ! printf '%s' \"\$v\" | grep -qx -E 'a+' || v=none"
pgq_case "a site split after the pipe" \
  "  printf '%s\\n' \"\$line\" |" "    grep -qE '^x' || continue"
pgq_case "a site split at a backslash" \
  "  printf '%s\\n' \"\$line\" \\" "    | grep -qF x || continue"
pgq_case "a filter in the middle" \
  "  printf '%s\\n' \"\$c\" | gr_docs | grep -q . || continue"
pgq_case "a split filter in the middle" \
  "  ! printf '%s\\n' \"\$f\" | grep -v '^\$' |" "    grep -qvE '/(A|B)\$' && continue"
pgq_case "a flag before -q" \
  "  printf '%s\\n' \"\$a\" | grep -F -q -- x"
pgq_case "an assignment before grep" \
  "  printf '%s\\n' \"\$a\" | LC_ALL=C grep -qxF -- x"
pgq_case "an option's argument before -q" \
  "  printf '%s\\n' \"\$a\" |& command egrep -m 1 -q x"

pgq_case "a comment after the pipe, then a blank line" \
  "  printf '%s\\n' \"\$a\" |  # why" "" "    grep -q x"
pgq_case "a quoted | # before the pipe" \
  "  printf '%s' '| # h' | grep -q h"

printf '%s\n' \
  "  # printf '%s' \"\$x\" | grep -q y" \
  "  grep -q y <<<\"\$x\" || printf 'no\\n'" \
  "  printf 'a\\n' || grep -q y f" \
  "  n=\"\$(printf '%s\\n' \"\$x\" | grep -c .)\"" \
  "  [ \"\$(printf '%s\\n' \"\$x\" | grep -c .)\" -eq 1 ]" >"$pgq_fix"
pgq_found="$(printf_grep_q_sites "$pgq_fix")"
if [ -z "$pgq_found" ]; then
  pass "passes a comment, a here-string, an || and a counting grep"
else
  fail "passes a comment, a here-string, an || and a counting grep"
  indent "$pgq_found"
fi
