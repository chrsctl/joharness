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

# <file>: each pipeline that pipes a printf into grep -q, as `line: text`.
# A small shell reader, not a line match: quotes, comments and heredoc bodies
# are skipped; `{ }`, `( )` and `$( )` nest. A group's printf feeds the pipe
# after it, a group after a pipe is fed by it, a `$( )` starts clean. A file
# it cannot read to the end is reported too: silence must mean clean.
printf_grep_q_sites() {
  awk '
    function push(k) {
      d++; kind[d] = k; q[d] = ""; word[d] = ""; nw[d] = 0; cases[d] = 0
      fed[d] = 0; up[d] = 0; here[d] = 0; made[d] = 0; at[d] = 0
    }
    function endword(   w) {
      w = word[d]; word[d] = ""
      if (!has[d]) return
      has[d] = 0
      if (nw[d] == 0) {
        if (w ~ /^(if|then|elif|else|while|until|do|!|\{|time)$/) {
          if (w == "{") group("{")
          return
        }
        if (w == "}" && kind[d] == "{") { close_(); return }
        if (w == "esac") { if (cases[d]) cases[d]--; return }
      }
      if (nw[d] == 0) at[d] = NR
      words[d, ++nw[d]] = w
      if (nw[d] == 1 && w == "case") cases[d]++
    }
    # The command words so far are complete: who is it, and is it fed?
    function judge(   i, w, c) {
      for (i = 1; i <= nw[d]; i++) {
        w = words[d, i]
        if (w ~ /^[[:alpha:]_][[:alnum:]_]*\+?=/) continue
        if (w ~ /^(command|builtin|env|exec|nice|nohup)$/) { c = w; continue }
        if (c != "" && w ~ /^-/) continue
        break
      }
      if (i > nw[d]) return
      w = words[d, i]
      sub(/^.*\//, "", w)
      if (w == "printf") made[d] = 1
      if (w !~ /^[ef]?grep$/ || !(up[d] || fed[d])) return
      for (i++; i <= nw[d]; i++) {
        w = words[d, i]
        if (w == "--") break
        if (w ~ /^-[[:alnum:]]*q/ || w == "--quiet" || w == "--silent") {
          if (!(at[d] in seen)) { seen[at[d]] = 1; printf "%d: %s\n", at[d], src[at[d]] }
          return
        }
      }
    }
    # End of a command; pipe says whether its output goes on.
    function cut(pipe) {
      endword(); judge(); nw[d] = 0
      if (pipe) { if (made[d] || here[d]) up[d] = 1; here[d] = 0 }
      else { if (made[d] || here[d]) out[d] = 1; made[d] = 0; here[d] = 0; up[d] = 0 }
    }
    function group(k,   f) {
      f = up[d] || fed[d]
      push(k); out[d] = 0; has[d] = 0
      if (k == "{" || k == "(") fed[d] = f
    }
    function close_(   o, k) {
      cut(0); o = out[d]; k = kind[d]; d--
      if ((k == "{" || k == "(") && o) here[d] = 1
    }
    function put(c) { word[d] = word[d] c; has[d] = 1 }
    BEGIN { push(""); has[d] = 0; out[d] = 0 }
    { src[NR] = $0 }
    nh {
      t = $0; if (dash[1]) sub(/^\t+/, "", t)
      if (t == end[1]) {
        for (i = 1; i < nh; i++) { end[i] = end[i + 1]; dash[i] = dash[i + 1] }
        nh--
      }
      next
    }
    {
      n = length($0); joined = 0
      for (i = 1; i <= n; i++) {
        c = substr($0, i, 1); c2 = substr($0, i, 2); m = q[d]
        if (m == "\047") { if (c == "\047") q[d] = ""; else put("Q"); continue }
        if (m == "$\047") {
          if (c == "\\") i++; else if (c == "\047") q[d] = ""
          continue
        }
        if (c == "\\") {
          if (i == n) { joined = 1; continue }
          i++; put(m == "\"" ? "Q" : substr($0, i, 1)); continue
        }
        if (substr($0, i, 3) == "$((") { put("Q"); push("$(("); has[d] = 0; i += 2; continue }
        if (c2 == "$(") { put("Q"); group("$("); i++; continue }
        if (c2 == "${") { put("Q"); push("${"); has[d] = 0; i++; continue }
        if (c == "`") {
          if (kind[d] == "`") close_(); else { put("Q"); group("`") }
          continue
        }
        if (m == "\"") { if (c == "\"") q[d] = ""; else put("Q"); continue }
        if (c == "\"") { q[d] = "\""; put(""); continue }
        if (c2 == "$\047") { q[d] = "$\047"; put("Q"); i++; continue }
        if (c == "\047") { q[d] = "\047"; put(""); continue }
        if (kind[d] == "${") { if (c == "}") d--; continue }
        if (kind[d] == "$((" || kind[d] == "((") {
          if (c == "(") par[d]++
          else if (c == ")") { if (par[d]) par[d]--; else { d--; i++ } }
          continue
        }
        if (kind[d] == "[[") { if (c2 == "]]") { d--; i++ } continue }
        if (c == "#" && !has[d]) break
        if (c == " " || c == "\t") { endword(); continue }
        if (c2 == "[[" && !has[d] && nw[d] == 0) { push("[["); has[d] = 0; i++; continue }
        if (c2 == "((" && !has[d] && nw[d] == 0) { push("(("); has[d] = 0; par[d] = 0; i++; continue }
        if (substr($0, i, 3) == "<<<") { endword(); i += 2; continue }
        if (c2 == "<<") {
          endword(); i += 2
          nh++; dash[nh] = substr($0, i, 1) == "-"
          rest = substr($0, i + dash[nh]); sub(/^[[:space:]]+/, "", rest)
          i = n - length(rest)
          match(rest, /^[\\\047"]?[^[:space:];&|<>()\047"]+[\047"]?/)
          w = substr(rest, 1, RLENGTH); i += RLENGTH; gsub(/[\\\047"]/, "", w)
          end[nh] = w
          continue
        }
        if (c == "<" || c == ">") {
          endword()
          if (substr($0, i + 1, 1) == "(") { group("<("); i++; continue }
          if (substr($0, i + 1, 1) ~ /[&|>]/) i++
          continue
        }
        if (c2 == "&>") { endword(); i++; continue }
        if (c2 == "&&" || c2 == "||" || c2 == ";;") { cut(0); wait_ = c2 != ";;"; i++; continue }
        if (c == "|") { cut(1); if (c2 == "|&") i++; wait_ = 1; continue }
        if (c == ";" || c == "&") { cut(0); continue }
        if (c == "(") { endword(); group("("); continue }
        if (c == ")") {
          endword()
          if (cases[d] || d == 1) { nw[d] = 0; continue }
          close_(); continue
        }
        put(c)
      }
      if (joined) next
      if (q[d] != "") { put("Q"); next }
      if (kind[d] == "[[" || kind[d] == "((" || kind[d] == "$((" || kind[d] == "${") next
      endword()
      # A trailing pipe, && or || carries the command to a later line.
      t = $0; sub(/[[:space:]]+#[^|&]*$/, "", t)
      if (nw[d] == 0 && wait_) next
      wait_ = 0
      cut(0)
    }
    END {
      if (d != 1 || q[d] != "" || nh) printf "%d: unread: quote, group or heredoc left open\n", NR
      else cut(0)
    }
  ' "$1"
}

# Every tracked script, not joharness.sh alone. This file is left out: its
# planted cases are sites on purpose.
pgq_found="$(cd "$ROOT" && git ls-files -z -- '*.sh' \
  ':(exclude).agents/harness/selftest/printf-grep-q.sh' |
  while IFS= read -r -d '' f; do
    printf_grep_q_sites "$f" | sed "s|^|${f}:|"
  done)"
if [ -z "$pgq_found" ]; then
  pass "no tracked script pipes a printf into grep -q"
else
  fail "no tracked script pipes a printf into grep -q"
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

pgq_case "a comment holding a quote after the pipe" \
  "  printf '%s\\n' \"\$a\" |  # don't" "    grep -q x"
pgq_case "a group over lines" \
  "  { printf 'a\\n'" "    printf 'b\\n'" "  } |" "    grep -q a"
pgq_case "a quoted argument over two lines" \
  "  printf '%s\\n' 'a" "b' | grep -q b"
pgq_case "a grep in a group" \
  "  printf '%s\\n' \"\$a\" | { grep -q x; }"
pgq_case "a pattern with ( and | before -q" \
  "  printf '%s\\n' \"\$a\" | grep -E -e '(a|b)' -q"
pgq_case "grep behind env" \
  "  printf '%s\\n' \"\$a\" | env LC_ALL=C grep -q x"
pgq_case "a backslashed grep" \
  "  printf '%s\\n' \"\$a\" | \\grep -q x"
pgq_case "a site inside \$( ) inside a string" \
  "  v=\"\$(printf x | grep -q x && echo y)\""
pgq_case "a site after a heredoc and a case" \
  "cat <<'EOF'" "don't (" "EOF" "case \$a in" "  b) printf x | grep -q x ;;" "esac"
pgq_case "a file left open" "  printf 'a"

printf '%s\n' \
  "  # printf '%s' \"\$x\" | grep -q y" \
  "  grep -q y <<<\"\$x\" || printf 'no\\n'" \
  "  printf 'a\\n' || grep -q y f" \
  "  n=\"\$(printf '%s\\n' \"\$x\" | grep -c .)\"" \
  "  [ \"\$(printf '%s\\n' \"\$x\" | grep -c .)\" -eq 1 ]" \
  "  git show \"\$(printf '%s\\n' \"\$x\" | awk '{ print }')\" | grep -q y" \
  "  { printf a; }; grep -q a f" >"$pgq_fix"
pgq_found="$(printf_grep_q_sites "$pgq_fix")"
if [ -z "$pgq_found" ]; then
  pass "passes a comment, a here-string, an || and a counting grep"
else
  fail "passes a comment, a here-string, an || and a counting grep"
  indent "$pgq_found"
fi
