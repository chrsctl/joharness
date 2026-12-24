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
# are skipped. A compound command's printf feeds the pipe after it, and one
# after a pipe is fed by it; a `$( )` starts clean. A file
# it cannot read to the end is reported too: silence must mean clean. Not
# read: script text held in a quoted string or heredoc, a `trap` or `eval`
# argument included.
printf_grep_q_sites() {
  awk '
    function push(k) {
      d++; kind[d] = k; q[d] = ""; word[d] = ""; nw[d] = 0; name[d] = 0; skip[d] = 0; patt[d] = 0
      fed[d] = 0; up[d] = 0; here[d] = 0; made[d] = 0; at[d] = 0
    }
    function endword(   w) {
      w = word[d]; word[d] = ""
      if (!has[d]) return
      has[d] = 0
      if (skip[d]) { skip[d] = 0; return }
      if (patt[d]) { if (w == "esac") close_(); return }
      if (nw[d] == 0) {
        if (w ~ /^(then|elif|else|do|!|time)$/) return
        if (w == "{") { group("{"); return }
        if (w ~ /^(if|while|until|for|select)$/) { group("kw"); return }
        if (w == "case") { group("case"); patt[d] = 1; return }
        if (w == "}" && kind[d] == "{") { close_(); return }
        if ((w ~ /^(fi|done)$/ && kind[d] == "kw") || (w == "esac" && kind[d] == "case")) {
          close_(); return
        }
        if (w == "function") { name[d] = 1; return }
        if (name[d]) { name[d] = 0; return }
      }
      if (nw[d] == 0) at[d] = NR
      words[d, ++nw[d]] = w
    }
    # The command words so far are complete: who is it, and is it fed?
    function judge(   i, w, c, t) {
      for (i = 1; i <= nw[d]; i++) {
        w = words[d, i]
        if (w ~ /^[[:alpha:]_][[:alnum:]_]*\+?=/) continue
        if (w ~ /^(command|builtin|env|exec|nice|nohup|stdbuf|timeout)$/) {
          c = w; if (w == "timeout") t = 1
          continue
        }
        if (c != "" && w ~ /^-/) {
          if ((c == "env" && w ~ /^-[uCS]$/) || (c == "nice" && w == "-n") ||
              (c == "timeout" && w ~ /^-[ks]$/)) i++
          continue
        }
        if (t) { t = 0; continue }
        break
      }
      if (i > nw[d]) return
      w = words[d, i]
      sub(/^.*\//, "", w)
      if (w == "gr_docs") made[d] = 1
      if (w == "printf" && (i == nw[d] || words[d, i + 1] != "-v")) made[d] = 1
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
      endword(); judge(); nw[d] = 0; skip[d] = 0
      if (pipe) { if (made[d] || here[d]) up[d] = 1; here[d] = 0 }
      else { if (made[d] || here[d]) out[d] = 1; made[d] = 0; here[d] = 0; up[d] = 0 }
    }
    function group(k,   f) {
      f = up[d] || fed[d]; wait_ = 0
      push(k); out[d] = 0; has[d] = 0
      if (k == "{" || k == "(" || k == "kw" || k == "case") fed[d] = f
    }
    function close_(   o, k) {
      cut(0); o = out[d]; k = kind[d]; d--; wait_ = 0
      if ((k == "{" || k == "(" || k == "kw" || k == "case") && o) here[d] = 1
    }
    function put(c) { word[d] = word[d] c; has[d] = 1; wait_ = 0 }
    BEGIN { push(""); has[d] = 0; out[d] = 0; wait_ = 0 }
    { src[NR] = $0 }
    nh {
      if (live[1] && $0 ~ /\$\(.*printf .*[|].*grep([[:space:]].*)?[[:space:]]-[[:alnum:]]*q/)
        printf "%d: %s\n", NR, $0
      t = $0; if (dash[1]) sub(/^\t+/, "", t)
      if (t == end[1]) {
        for (i = 1; i < nh; i++) { end[i] = end[i + 1]; dash[i] = dash[i + 1]; live[i] = live[i + 1] }
        nh--
      }
      next
    }
    {
      n = length($0); joined = 0
      for (i = 1; i <= n; i++) {
        c = substr($0, i, 1); c2 = substr($0, i, 2); m = q[d]
        if (m == "\047") { if (c == "\047") q[d] = ""; else put(c); continue }
        if (m == "$\047") {
          if (c == "\\") i++; else if (c == "\047") q[d] = ""
          continue
        }
        if (c == "\\") {
          if (i == n) { joined = 1; continue }
          i++; put(substr($0, i, 1)); continue
        }
        if (substr($0, i, 3) == "$((") { put("Q"); push("$(("); has[d] = 0; i += 2; continue }
        if (c2 == "$(") { put("Q"); group("$("); i++; continue }
        if (c2 == "${") { put("Q"); push("${"); has[d] = 0; dq[d] = m == "\""; i++; continue }
        if (c == "`") {
          if (kind[d] == "`") close_(); else { put("Q"); group("`") }
          continue
        }
        if (m == "\"") { if (c == "\"") q[d] = ""; else put(c); continue }
        if (c == "\"") { q[d] = "\""; put(""); continue }
        if (c2 == "$\047") { q[d] = "$\047"; put("Q"); i++; continue }
        if (c == "\047" && !(kind[d] == "${" && dq[d])) { q[d] = "\047"; put(""); continue }
        if (kind[d] == "${") { if (c == "}") d--; continue }
        if (kind[d] == "$((" || kind[d] == "((") {
          if (c == "(") par[d]++
          else if (c == ")") { if (par[d]) par[d]--; else { d--; i++ } }
          continue
        }
        if (kind[d] == "[[") {
          if (c2 == "]]" && substr($0, i - 1, 1) ~ /^[ \t]?$/) { d--; i++ }
          continue
        }
        if (c == "#" && !has[d]) break
        if (c == " " || c == "\t") { endword(); continue }
        if (c2 == "[[" && !has[d] && nw[d] == 0 && substr($0, i + 2, 1) ~ /^[ \t]?$/) { push("[["); has[d] = 0; i++; continue }
        if (c2 == "((" && !has[d] && nw[d] == 0) { push("(("); has[d] = 0; par[d] = 0; i++; continue }
        if (substr($0, i, 3) == "<<<") { endword(); i += 2; continue }
        if (c2 == "<<") {
          endword(); i += 2
          nh++; dash[nh] = substr($0, i, 1) == "-"
          rest = substr($0, i + dash[nh]); sub(/^[[:space:]]+/, "", rest)
          i = n - length(rest)
          match(rest, /^(\047[^\047]*\047|"[^"]*"|\\?[^[:space:];&|<>()\047"]+)/)
          w = substr(rest, 1, RLENGTH); i += RLENGTH; live[nh] = w !~ /[\\\047"]/; gsub(/[\\\047"]/, "", w)
          end[nh] = w
          continue
        }
        if (c == "<" || c == ">") {
          if (has[d] && word[d] ~ /^[0-9]+$/) { word[d] = ""; has[d] = 0 }
          endword()
          if (substr($0, i + 1, 1) == "(") { skip[d] = 0; group("<("); i++; continue }
          if (substr($0, i + 1, 1) ~ /[&|>]/) i++
          skip[d] = 1
          continue
        }
        if (c2 == "&>") { endword(); skip[d] = 1; i++; continue }
        if (patt[d] && (c == "|" || c == "(")) { endword(); continue }
        if (c2 == ";;" || c2 == ";&") {
          cut(0); if (kind[d] == "case") patt[d] = 1
          i++; if (substr($0, i + 1, 1) == "&") i++
          continue
        }
        if (c2 == "&&" || c2 == "||") { cut(0); wait_ = 1; i++; continue }
        if (c == "|") { cut(1); if (c2 == "|&") i++; wait_ = 1; continue }
        if (c == ";" || c == "&") { cut(0); continue }
        if (c == "(" && substr($0, i + 1) ~ /^[[:space:]]*\)/) {
          endword(); nw[d] = 0; i += index(substr($0, i + 1), ")"); continue
        }
        if (c == "(") { endword(); group("("); continue }
        if (c == ")") {
          endword()
          if (patt[d] || d == 1) { patt[d] = 0; nw[d] = 0; continue }
          close_(); continue
        }
        put(c)
      }
      if (joined) next
      if (q[d] != "") { put("Q"); next }
      if (kind[d] == "[[" || kind[d] == "((" || kind[d] == "$((" || kind[d] == "${") next
      endword()
      # A trailing pipe, && or || carries the command to a later line.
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

# <dir>: the sites in every tracked script of that checkout, not joharness.sh
# alone. An empty list or a reader that died is not a clean tree.
pgq_tree() {
  [ -n "$(git -C "$1" ls-files -- '*.sh')" ] || { echo "no tracked script listed"; return; }
  (cd "$1" && git ls-files -z -- '*.sh' |
    while IFS= read -r -d '' f; do
      { printf_grep_q_sites "$f" || echo 'reader failed'; } | sed "s|^|${f}:|"
    done)
}
pgq_found="$(pgq_tree "$ROOT")"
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
  local got
  got="$(printf_grep_q_sites "$pgq_fix")"
  if [ -n "$got" ] && [[ "$got" != *"unread:"* ]]; then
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
pgq_case "a site after a case pattern named while" \
  "case \$a in" "  while) : ;;" "esac" "printf x | grep -q x"
pgq_case "a site after a loop fed by <( )" \
  "for a in b; do :; done < <(echo)" "printf x | grep -q x"
pgq_case "gr_docs into grep, fed by git" \
  "git diff --name-only | gr_docs | grep -q . && continue"
pgq_case "a site after a [[ ]] holding a class and a #" \
  "[[ \$x =~ [[:space:]]# ]] && printf x | grep -q x"
pgq_case "a group around a [[ ]] ending a class in a paren" \
  "{ printf x" "[[ \$x =~ ([[:digit:]]) ]]" "} | grep -q x"
pgq_case "a site after a case pattern opening with a class" \
  "case \$a in" "  [[:space:]]*) : ;;" "esac" "printf x | grep -q x"
pgq_case "a one-line function body" \
  "has() { printf x | grep -q x; }"
pgq_case "a function keyword body" \
  "function has { printf x | grep -q x; }"
pgq_case "a loop into grep" \
  "for a in b; do" "  printf '%s\\n' \"\$a\"" "done | grep -q b"
pgq_case "an if into grep" \
  "if a; then printf x; fi | grep -q x"
pgq_case "a case into grep" \
  "case a in a) printf x ;; esac | grep -q x"
pgq_case "a grep in a fed loop" \
  "printf x | while read -r l; do grep -q x; done"
pgq_case "a \$( ) in an unquoted heredoc" \
  "cat <<EOF" "\$(printf x | grep -q x)" "EOF"
pgq_case "a redirect before printf" "2>/dev/null printf x | grep -q x"
pgq_case "a redirect before grep" "printf x | >/dev/null grep -q x"
pgq_case "an env option's word" "printf x | env -u FOO grep -q x"
pgq_case "grep behind nice and timeout" \
  "printf x | nice -n 5 timeout 5 grep -q x"
pgq_case "a quoted -q" "printf x | grep '-q' x"
pgq_case "a site after a quote in \"\${ }\"" \
  "echo \"\${a:-'}\"; printf x | grep -q x"
pgq_case "a site after a quoted delimiter with a blank" \
  "cat << 'E F'" "'" "E F" "printf x | grep -q x"

printf '%s' "printf 'a" >"$pgq_fix"
expect "a file left open is reported, not passed" \
  "1: unread: quote, group or heredoc left open" \
  "$(printf_grep_q_sites "$pgq_fix")"

printf '%s\n' \
  "  # printf '%s' \"\$x\" | grep -q y" \
  "  grep -q y <<<\"\$x\" || printf 'no\\n'" \
  "  printf 'a\\n' || grep -q y f" \
  "  n=\"\$(printf '%s\\n' \"\$x\" | grep -c .)\"" \
  "  [ \"\$(printf '%s\\n' \"\$x\" | grep -c .)\" -eq 1 ]" \
  "  git show \"\$(printf '%s\\n' \"\$x\" | awk '{ print }')\" | grep -q y" \
  "  { printf a; }; grep -q a f" \
  "  true && { printf a; }" \
  "  echo b | grep -q b" \
  "  printf -v a x | grep -q x" \
  "  has() { printf a; }" \
  "  a=(); echo b | grep -q b" >"$pgq_fix"
pgq_found="$(printf_grep_q_sites "$pgq_fix")"
if [ -z "$pgq_found" ]; then
  pass "passes a comment, a here-string, an || and a counting grep"
else
  fail "passes a comment, a here-string, an || and a counting grep"
  indent "$pgq_found"
fi

pgq_repo="${TMP}/printf-grep-q.repo"
git init -q "$pgq_repo"
expect "a checkout with no script is not a clean one" \
  "no tracked script listed" "$(pgq_tree "$pgq_repo")"
mkdir -p "${pgq_repo}/deep"
printf '%s\n' "printf x | grep -q x" >"${pgq_repo}/deep/other.sh"
git -C "$pgq_repo" add deep/other.sh
expect "the scan reads a tracked script below the root" \
  "deep/other.sh:1: " "$(pgq_tree "$pgq_repo")"
