#!/usr/bin/env bash
# Inject the queue into session context: what a fresh session picks up, and
# which agent tier that work wants.

set -uo pipefail

# core.quotePath=false for every git call from here, appended so the caller's
# own GIT_CONFIG_* entries stay: quoted, a non-ASCII name ends in `"`, not
# `.md`, and the name readers drop it (issue 1047).
qp_n="${GIT_CONFIG_COUNT:-0}"
case "$qp_n" in
  *[!0-9]*) ;; # git refuses this itself
  *) qp_n=$((10#$qp_n))
    export "GIT_CONFIG_KEY_${qp_n}=core.quotePath" \
      "GIT_CONFIG_VALUE_${qp_n}=false" "GIT_CONFIG_COUNT=$((qp_n + 1))" ;;
esac
unset qp_n

# Two levels, not one: this script lives at .agents/harness/, so the repo root
# is two up.
PROJECT_DIR="${CLAUDE_PROJECT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
PLANS_DIR="docs/plans"
RESEARCH_DIR="docs/research"
PRODUCT_DIR="docs/product"
BASE_BRANCH="${HANDOVER_BASE_BRANCH:-main}"
MAX_ENTRIES="${QUEUE_MAX_ENTRIES:-10}"

# Names print unquoted, so bidi and C1 bytes in another branch's file name
# would reach the session raw: shown as `?` (joharness.sh:fast_lane_show).
show_safe() {
  LC_ALL=C sed -e $'s/\302[\200-\237]/?/g' -e $'s/\330\234/?/g' \
    -e $'s/\342\200[\216\217\252-\256]/?/g' -e $'s/\342\201[\246-\251]/?/g' |
    LC_ALL=C awk '
      BEGIN { for (i = 128; i < 256; i++) ord[sprintf("%c", i)] = i }
      function cont(c) { return (c in ord) && ord[c] < 192 }
      # The length of the valid UTF-8 sequence opening at i; 0 = none.
      # A plain read of an absent key creates it, and `in` then lies.
      function val(c) { return (c in ord) ? ord[c] : 0 }
      function seq(s, i,   b, n, c, k) {
        b = val(substr(s, i, 1)); c = val(substr(s, i + 1, 1))
        if (b >= 194 && b <= 223) n = 2
        else if (b >= 224 && b <= 239) n = 3
        else if (b >= 240 && b <= 244) n = 4
        else return 0
        for (k = 1; k < n; k++) if (!cont(substr(s, i + k, 1))) return 0
        if ((b == 224 && c < 160) || (b == 237 && c > 159) ||
            (b == 240 && c < 144) || (b == 244 && c > 143)) return 0
        return n
      }
      !/[\200-\237]/ { print; next }
      {
        out = ""; len = length($0)
        for (i = 1; i <= len; i += n) {
          ch = substr($0, i, 1); n = 1
          if (ch in ord) {
            k = seq($0, i)
            if (k) n = k
            else if (ord[ch] < 160) { out = out "?"; continue }
          }
          out = out substr($0, i, n)
        }
        print out
      }'
}
# The whole report through it, by running again: it prints in many places.
if [ "${1:-}" != --raw ]; then
  bash "${BASH_SOURCE[0]}" --raw | show_safe
  # The run's own status: dispatch reads a failed hook as UNREADABLE.
  exit "${PIPESTATUS[0]}"
fi

cd "$PROJECT_DIR" 2>/dev/null || exit 0
git rev-parse --git-dir >/dev/null 2>&1 || exit 0

# The queue lives on the base branch. Prefer the remote view (just fetched),
# fall back to a local base branch, then to HEAD for a repo with no remote.
ref=""
for candidate in "origin/${BASE_BRANCH}" "${BASE_BRANCH}" HEAD; do
  if git rev-parse --verify --quiet "$candidate" >/dev/null 2>&1; then
    ref="$candidate"
    break
  fi
done
[ -n "$ref" ] || exit 0

# Frontmatter values from a document on stdin, one per line in the order asked.
fields() {
  awk -v keys="$*" '
    BEGIN { n = split(keys, k, " ") }
    NR == 1 && $0 != "---" { exit }
    NR > 1  && $0 == "---" { exit }
    {
      for (i = 1; i <= n; i++) {
        if (i in v) continue
        if (match($0, "^" k[i] ":[[:space:]]*")) {
          s = substr($0, RLENGTH + 1)
          sub(/[[:space:]]+#.*$/, "", s)
          sub(/[[:space:]]+$/, "", s)
          v[i] = s
        }
      }
    }
    END { for (i = 1; i <= n; i++) { if (i in v) print v[i]; else print "" } }'
}

# One field, the common case. A wrapper and not a second parser.
field() { fields "$1"; }

# Bare name from a path-or-name-or-file value: strip directories and .md, so
# `docs/plans/x.md`, `x.md` and `x` all mean x.
stem() {
  local s="${1##*/}"
  printf '%s' "${s%.md}"
}

queue_files() {
  git ls-tree -r --name-only "$ref" -- "$1" 2>/dev/null |
    LC_ALL=C grep -E '\.md$' | LC_ALL=C grep -vE '/(TEMPLATE|README|VISION|SCOUT|RETIRED)\.md$'
}

plans="$(queue_files "$PLANS_DIR")"
research="$(queue_files "$RESEARCH_DIR")"
reqs="$(queue_files "$PRODUCT_DIR")"

printf '\n== Queue (protocol: .agents/docs/plans.md) ==\n\n'

# Every ref already merged into the queue's base ref, banked in ONE process.
merged_refs="$(
  git for-each-ref --format='%(refname:short)' --merged "$ref" refs/remotes \
    2>/dev/null
)"

NL=$'\n'
TAB=$'\t'
# Exact-line match, never substring: `origin/claude/foo` is a substring of
# `origin/claude/foo-2`, and a substring test would skip a live branch as
# merged.
merged_nl="${NL}${merged_refs}${NL}"
ref_merged() {
  case "$merged_nl" in
    *"${NL}${1}${NL}"* ) return 0 ;;
  esac
  return 1
}

# Claims: every unmerged remote branch's workstream files, each `plan:` field a
# claim edge onto a plan here.
# Blob ids ride on the tree listings, the base's read once: one `ls-tree`
# per branch, never a `rev-parse` per file and side.
claims="$(
  base_blobs="$(git ls-tree -r "origin/${BASE_BRANCH}" -- docs/handover 2>/dev/null)"
  git for-each-ref --format='%(refname:short)' refs/remotes 2>/dev/null |
    while IFS= read -r short; do
      case "$short" in "origin/HEAD" | "origin/${BASE_BRANCH}") continue ;; esac
      ref_merged "$short" && continue
      git ls-tree -r "$short" -- docs/handover 2>/dev/null |
        while IFS=$'\t' read -r meta wf; do
          case "$wf" in */TEMPLATE.md | */README.md | */RETIRED.md) continue ;; *.md) ;; *) continue ;; esac
          # Inherited unchanged from a rotted copy on the base branch = not
          # this branch's claim; counting it would let one rot event mark a
          # plan claimed on every branch cut after it.
          case "${NL}${base_blobs}${NL}" in
            *" ${meta##* }${TAB}${wf}${NL}"*) continue ;;
          esac
          wdoc="$(git show "${short}:${wf}" 2>/dev/null)"
          { read -r p; read -r pstatus; } \
            <<<"$(printf '%s\n' "$wdoc" | fields plan status)"
          p="${p##*/}"; p="${p%.md}"
          { [ -n "$p" ] && [ "$p" != "none" ]; } || continue
          case "$pstatus" in
            in-progress | blocked | review | done | abandoned) ;;
            *) pstatus="unreadable" ;;
          esac
          printf '%s\t%s\t%s\n' "$p" "$short" "$pstatus"
        done
    done
)"

# <stem>: the branch of the first claim on it not abandoned, as
# `awk -F'\t' '$1 == s && $3 != "abandoned" { print $2; exit }'` reads the
# claims, in builtins: it runs once per plan and per question.
claim_of() {
  local l a b c
  while IFS= read -r l; do
    a="${l%%"${TAB}"*}"; l="${l#*"${TAB}"}"
    b="${l%%"${TAB}"*}"; c="${l#*"${TAB}"}"; c="${c%%"${TAB}"*}"
    if [ "$a" = "$1" ] && [ "$c" != abandoned ]; then printf '%s\n' "$b"; return 0; fi
  done <<<"$claims"
}

# CLAIMS whose manager stopped on a human — the pair, never the branch alone.
claim_blocked_pairs="$(awk -F'\t' '$3 == "blocked" { print $1 "@" $2 }' <<<"$claims" |
  sort -u | paste -sd' ' -)"

# Open plan names, for dependency edges.
stems="$(
  while IFS= read -r f; do
    [ -n "$f" ] || continue
    stem "$f"
    printf '\n'
  done <<<"$plans"
)"

# Open requirement names: a plan's `needs:` may name one nobody has planned
# yet, and is blocked while its file exists (.agents/docs/graph.md, `needs`).
qstems="$(
  while IFS= read -r f; do
    [ -n "$f" ] || continue
    stem "$f"
    printf '\n'
  done <<<"$reqs"
)"

# Open question names, for the `research:` edge.
rstems="$(
  while IFS= read -r f; do
    [ -n "$f" ] || continue
    stem "$f"
    printf '\n'
  done <<<"$research"
)"

# The LAST line is always the pointer at the readers that order.
trap 'printf "\nORCHESTRATED: this hook reports; a manager works the item its prompt\nnames, the orchestrator reads ./joharness.sh dispatch and spawns.\n"' EXIT

qc_protocol=()
while IFS= read -r qc_p; do
  [ -n "$qc_p" ] && qc_protocol+=("$qc_p")
done < <("${PROJECT_DIR}/joharness.sh" protocol-paths 2>/dev/null)
# A checkout whose entrypoint cannot list the boundary — a consumer carrying a
# joharness.sh older than the subcommand, or none at all.
qc_boundary=1
[ "${#qc_protocol[@]}" -gt 0 ] || qc_boundary=0

# Where one plan's declared scope sits relative to that boundary.
qc_scope_class() {
  local raw="$1" entry p seen=0 protocol=0 unset_f=""
  qc_class=unknown
  [ "$qc_boundary" -eq 1 ] || return 0

  # Split on the COMMA alone, then trim.
  case $- in *f*) ;; *) unset_f=1 ;; esac
  set -f
  local IFS=','
  for entry in $raw; do
    entry="${entry#"${entry%%[![:space:]]*}"}"
    entry="${entry%"${entry##*[![:space:]]}"}"
    case "$entry" in
      [Ss][Hh][Aa][Rr][Ee][Dd]:*)
        entry="${entry#*:}"
        entry="${entry#"${entry%%[![:space:]]*}"}" ;;
    esac
    # `none` is the template's explicit no-paths value and it is the same
    # answer as no key at all.
    case "$entry" in '' | [Nn][Oo][Nn][Ee]) continue ;; esac
    seen=$((seen + 1))
    # git's pathspec rule, and nothing more.
    for p in "${qc_protocol[@]}"; do
      case "$entry" in "$p" | "$p"/*) protocol=$((protocol + 1)); break ;; esac
    done
  done
  [ -z "$unset_f" ] || set +f

  [ "$seen" -gt 0 ] || return 0
  if [ "$protocol" -eq 0 ]; then qc_class=clear
  elif [ "$seen" -eq "$protocol" ]; then qc_class=only
  else qc_class=some
  fi
}

# A requirement's clauses: the top-level list items of its `## Satisfied when`
# section, numbered by position, read from the requirement on stdin. Bullets
# and numbered items both count; indented lines and fenced blocks do not. The
# file is DATA: counted, never acted on. Same reader as joharness.sh's
# `req_clause_count`; the selftest feeds both one fixture.
qc_clause_count() {
  awk '
    /^(```|~~~)/ { fence = !fence; next }
    fence { next }
    /^## / { sec = (tolower($0) ~ /^## satisfied when[[:space:]]*$/); next }
    /^# / { sec = 0; next }
    sec && /^([-*+]|[0-9]+[.)])[[:space:]]/ { n++ }
    END { print n + 0 }'
}

# A plan's `serves:` as the queue reads it: `all` when the key is absent or
# says `all`, else the clause numbers it names, comma-joined, possibly none.
# Absent and empty are NOT one value: no key keeps today's meaning, `serves:`
# with no number serves nothing. Only digits leave here — the value reaches a
# label. $1 = value, $2 = 1 when the key is present.
qc_serves() {
  local t out=""
  local -a tl
  [ "$2" = 1 ] || { printf 'all'; return 0; }
  read -ra tl <<<"${1//,/ }"
  for t in ${tl[@]+"${tl[@]}"}; do
    case "$t" in
      all) printf 'all'; return 0 ;;
      '' | *[!0-9]*) continue ;;
    esac
    t="${t#"${t%%[!0]*}"}"
    { [ -n "$t" ] && [ "${#t}" -le 6 ]; } || continue
    out="${out:+${out},}${t}"
  done
  printf '%s' "$out"
}

# One row per plan: rank, added-epoch, path, label, served requirement.
rows_raw="$(
  while IFS= read -r f; do
    [ -n "$f" ] || continue
    doc="$(git show "${ref}:${f}" 2>/dev/null)"
    # An unreadable plan is NOT an absent plan.
    [ -n "$doc" ] || continue
    # `scope` rides the SAME pass.
    { read -r urgency; read -r agent; read -r effort
      read -r needs;   read -r requirement; read -r rneeds; read -r scope; } \
      <<<"$(printf '%s\n' "$doc" | fields urgency agent effort needs requirement research scope)"
    requirement="$(stem "$requirement")"
    # The scope as read here, for scope_split below: no second read.
    printf 'SCP\t%s\t%s\n' "$f" "$scope"
    # Which of the requirement's clauses this plan serves (#626): one SRV
    # line per plan naming a requirement, read by the listing below.
    if [ -n "$requirement" ] && [ "$requirement" != "none" ]; then
      has_serves="$(printf '%s\n' "$doc" | awk '
        NR == 1 && $0 != "---" { exit }
        NR > 1  && $0 == "---" { exit }
        /^serves:/ { print 1; exit }')"
      printf 'SRV\t%s\t%s\n' "$requirement" \
        "$(qc_serves "$(printf '%s\n' "$doc" | field serves)" "$has_serves")"
    fi
    added="$(git log --diff-filter=A --format=%ct -1 "$ref" -- "$f" 2>/dev/null)"

    blockers=""
    if [ -n "$needs" ]; then
      read -ra need_list <<<"${needs//,/ }"
      [ "${#need_list[@]}" -gt 0 ] || need_list=("")
      for n in "${need_list[@]}"; do
        n="$(stem "$n")"
        # 'none' = the template's explicit no-dependencies value.
        { [ -n "$n" ] && [ "$n" != "none" ]; } || continue
        if grep -qxF -- "$n" <<<"$stems"; then
          blockers="${blockers:+${blockers}, }${n}"
        elif grep -qxF -- "$n" <<<"$qstems"; then
          blockers="${blockers:+${blockers}, }${n} (open requirement)"
        fi
      done
    fi

    if [ -n "$rneeds" ]; then
      read -ra rneed_list <<<"${rneeds//,/ }"
      [ "${#rneed_list[@]}" -gt 0 ] || rneed_list=("")
      for n in "${rneed_list[@]}"; do
        n="$(stem "$n")"
        { [ -n "$n" ] && [ "$n" != "none" ]; } || continue
        printf 'REF\t%s\n' "$n"
        grep -qxF -- "$n" <<<"$rstems" &&
          blockers="${blockers:+${blockers}, }${n} (open question)"
      done
    fi

    claimed_on="$(claim_of "$(stem "$f")")"

    # The boundary, applied to this plan.
    scope_note=""
    scope_derank=""
    if [ "$qc_boundary" -eq 1 ]; then
      qc_scope_class "$scope"
      # Two marked classes, two labels, one de-rank.
      case "$qc_class" in
        only)    scope_note=", CORE ONLY: scope is all core paths"
                 scope_derank=1 ;;
        some)    scope_note=", CORE ONLY: scope includes a core path"
                 scope_derank=1 ;;
        unknown) scope_note=", scope undeclared: protocol boundary unchecked" ;;
      esac
    fi

    rank=1
    [ "$urgency" = "urgent" ] && rank=0
    [ -z "$claimed_on" ] || rank=$((rank + 2))
    [ -z "$blockers" ] || rank=$((rank + 4))
    # After every free plan: its core edit waits on a human merge.
    [ -z "$scope_derank" ] || rank=$((rank + 2))
    printf 'ROW\t%s\t%s\t%s\t[%s, agent: %s, effort: %s%s%s%s]\t%s\n' \
      "$rank" "${added:-9999999999}" "$f" \
      "${urgency:-normal}" "${agent:-sonnet}" "${effort:-high}" \
      "$scope_note" \
      "${blockers:+, blocked by: ${blockers}}" \
      "${claimed_on:+, claimed on ${claimed_on}}" \
      "${requirement:-none}"
  done <<<"$plans"
)"
rows="$(awk -F'\t' '$1 == "ROW"' <<<"$rows_raw" | cut -f2- |
  sort -t$'\t' -k1,1n -k2,2n)"
# Each plan's raw `scope:` as the pass above read it: `\n<path>\t<scope>`.
plan_scopes="$NL"
while IFS= read -r l; do
  case "$l" in "SCP${TAB}"*) l="${l#SCP"${TAB}"}"; plan_scopes="${plan_scopes}${l}${NL}" ;; esac
done <<<"$rows_raw"

# Stems the open plans route to, one per line — the referenced half of the
# node test the research listing applies below.
plan_rrefs="$(awk -F'\t' '$1 == "REF" { print $2 }' <<<"$rows_raw")"

# Open questions, same ordering as plans and the same tier field.
rrows_raw="$(
  while IFS= read -r f; do
    [ -n "$f" ] || continue
    doc="$(git show "${ref}:${f}" 2>/dev/null)"
    [ -n "$doc" ] || continue
    { read -r urgency; read -r agent; read -r effort; read -r grad
      read -r rq; } \
      <<<"$(printf '%s\n' "$doc" | fields urgency agent effort graduates research)"
    if [ -z "$rq" ] && ! grep -qxF -- "$(stem "$f")" <<<"$plan_rrefs"; then
      printf 'DOC\t%s\n' "$f"
      continue
    fi
    added="$(git log --diff-filter=A --format=%ct -1 "$ref" -- "$f" 2>/dev/null)"
    # Same claims map as plans, read with the same key.
    rclaimed="$(claim_of "$(stem "$f")")"
    rank=1
    [ "$urgency" = "urgent" ] && rank=0
    [ -z "$rclaimed" ] || rank=$((rank + 2))
    printf 'ROW\t%s\t%s\t%s\t[%s, agent: %s, effort: %s, graduates: %s%s]\n' \
      "$rank" "${added:-9999999999}" "$f" \
      "${urgency:-normal}" "${agent:-opus}" "${effort:-high}" \
      "${grad:-none}" "${rclaimed:+, claimed on ${rclaimed}}"
  done <<<"$research"
)"
rrows="$(awk -F'\t' '$1 == "ROW"' <<<"$rrows_raw" | cut -f2- |
  sort -t$'\t' -k1,1n -k2,2n)"
research_count="$(printf '%s\n' "$rrows" | grep -c . || :)"
case "$research_count" in ''|*[!0-9]*) research_count=0 ;; esac
# Documents routing skipped: real files, deliberately not questions, and
# subtracted below so they never masquerade as unreadable ones.
qc_research_docs="$(awk -F'\t' '$1 == "DOC" { c++ } END { print c + 0 }' <<<"$rrows_raw")"
case "$qc_research_docs" in ''|*[!0-9]*) qc_research_docs=0 ;; esac

# A question the loop could not read is NOT an absent question.
qc_research_unreadable=$(( $(printf '%s\n' "$research" | grep -c . || :) -
                           research_count - qc_research_docs ))
[ "$qc_research_unreadable" -ge 0 ] || qc_research_unreadable=0

# One printer, two call sites: the plans-empty branch prints questions and
# exits, the normal path prints them under the plan table.
qc_warn_research_unreadable() {
  [ "$qc_research_unreadable" -gt 0 ] || return 0
  printf '\n%d research file(s) on %s could not be read — not counted, and\n' \
    "$qc_research_unreadable" "$ref"
  printf 'NOT an edge. A queue that cannot be read is not a queue that is\n'
  printf 'empty. Fix or delete them before treating this queue as exhausted.\n'
}

qc_print_research() {
  [ "$research_count" -gt 0 ] || return 0
  printf '\nOpen questions (protocol: .agents/docs/research.md):\n'
  local rt=0 rf rlabel
  while IFS=$'\t' read -r _ _ rf rlabel; do
    [ -n "$rf" ] || continue
    rt=$((rt + 1))
    [ "$rt" -le "$MAX_ENTRIES" ] || continue
    printf '  %s  %s\n' "$rf" "$rlabel"
  done <<<"$rrows"
  [ "$rt" -le "$MAX_ENTRIES" ] ||
    printf '  (+%d more not shown; raise QUEUE_MAX_ENTRIES to list)\n' \
      "$((rt - MAX_ENTRIES))"
}

served="$(awk -F'\t' '$5 != "" && $5 != "none" { print $5 }' <<<"$rows")"
# requirement<TAB>serves, one line per open plan naming a requirement.
qc_srv="$(awk -F'\t' '$1 == "SRV" { print $2 "\t" $3 }' <<<"$rows_raw")"

# `serves:` of the plans naming requirement <stem> that were retired on the
# queue's line, one value per line as qc_serves prints it. A clause a merged
# plan built is served: counting open plans alone re-offered it (r1). Only
# retirements after the requirement file's last add: a stem reused for a new
# requirement inherits nothing from the old one's plans (r20). -G narrows to
# deletions carrying the stem; the exact compare decides. --no-renames: a
# retire beside a similar new plan reads as a rename otherwise (r12).
qc_retired_serves() {
  local line c="" pf pdoc radd
  radd="$(git log -1 --full-history --no-renames --diff-filter=A --format=%H \
    "$ref" -- "${PRODUCT_DIR}/${1}.md" 2>/dev/null)"
  git log --full-history --no-renames --diff-filter=D \
    -G"^requirement:.*${1//./\\.}" \
    --format='C %H' --name-only "${radd:+${radd}..}${ref}" -- "$PLANS_DIR" 2>/dev/null |
    while IFS= read -r line; do
      case "$line" in
        'C '*) c="${line#C }"; continue ;;
        "$PLANS_DIR"/*.md) pf="$line" ;;
        *) continue ;;
      esac
      pdoc="$(git show "${c}^:${pf}" 2>/dev/null)" || continue
      [ "$(stem "$(printf '%s\n' "$pdoc" | field requirement)")" = "$1" ] || continue
      qc_serves "$(printf '%s\n' "$pdoc" | field serves)" \
        "$(printf '%s\n' "$pdoc" | awk '
          NR == 1 && $0 != "---" { exit }
          NR > 1  && $0 == "---" { exit }
          /^serves:/ { print 1; exit }')"
      printf '\n'
    done
}

# <clause count> <serves values, one per line>: the clause numbers none
# names, `2, 4`; empty when every clause is named.
qc_missing() {
  awk -v n="$1" -v sv="$(paste -sd, - <<<"$2")" 'BEGIN {
    split(sv, a, ","); for (i in a) h[a[i]] = 1
    for (i = 1; i <= n; i++) if (!(i in h)) o = o (o == "" ? "" : ", ") i
    print o }'
}

# The clauses of requirement <stem> no plan serves, `2, 4`, from the
# requirement on stdin; empty when every clause is served. PARTLY PLANNED is
# a requirement some open plan names whose union of `serves:` misses a
# clause; one plan reading `all` serves every clause. Retired plans count,
# read only when the open plans leave it partial (0.25s on 3237 commits,
# measured 2026-10-25; qc_unserved_retired reads them for a requirement no
# open plan names).
qc_unserved() {
  local sv count miss
  sv="$(awk -F'\t' -v s="$1" '$1 == s { print $2 }' <<<"$qc_srv")"
  grep -qx 'all' <<<"$sv" && return 0
  count="$(qc_clause_count)"
  miss="$(qc_missing "$count" "$sv")"
  [ -n "$miss" ] || return 0
  sv="${sv}${NL}$(qc_retired_serves "$1")"
  grep -qx 'all' <<<"$sv" && return 0
  qc_missing "$count" "$sv"
}

# A requirement NO open plan names, from the requirement on stdin: the
# clauses its retired plans left unserved, when those plans declared some
# and built at least one; else empty, and it reads UNPLANNED as before. The
# last partial plan cannot delete the requirement, so it retires alone, and
# the planner must still be told which clauses stand built (r10). Every
# clause built and the file still standing reads UNPLANNED, as before: that
# planning pass is exit 3's (r22).
qc_unserved_retired() {
  local sv count miss
  sv="$(qc_retired_serves "$1")"
  [ -n "${sv//[[:space:]]/}" ] || return 0
  grep -qx 'all' <<<"$sv" && return 0
  count="$(qc_clause_count)"
  miss="$(qc_missing "$count" "$sv")"
  [ -n "$miss" ] || return 0
  [ "$(awk -F', ' '{ print NF }' <<<"$miss")" -lt "$count" ] || return 0
  printf '%s' "$miss"
}
unplanned=""
if [ -n "$reqs" ]; then
  qc_item_stems="$(printf '%s\n%s\n' "$plans" "$research" |
    while IFS= read -r qf; do [ -z "$qf" ] || { stem "$qf"; printf '\n'; }; done)"
  # Every open item a `needs:` can name: plans, questions, requirements.
  qc_need_stems="$(printf '%s\n%s\n%s\n' "$plans" "$research" "$reqs" |
    while IFS= read -r qf; do [ -z "$qf" ] || { stem "$qf"; printf '\n'; }; done)"
  unplanned="$(
    while IFS= read -r rf; do
      [ -n "$rf" ] || continue
      rs="$(stem "$rf")"
      rdoc="$(git show "${ref}:${rf}" 2>/dev/null)"
      # Planned = silent, unless the plans serve only some of its clauses.
      rpartly=""
      if grep -qxF -- "$rs" <<<"$served"; then
        rpartly="$(printf '%s\n' "$rdoc" | qc_unserved "$rs")"
        [ -n "$rpartly" ] || continue
      else
        rpartly="$(printf '%s\n' "$rdoc" | qc_unserved_retired "$rs")"
      fi
      { read -r rprio; read -r rneeds; read -r rhold; } \
        <<<"$(printf '%s\n' "$rdoc" | fields priority needs hold)"
      # The graph's vocabulary, never passed through: this value lands in
      # the label, and `claimed on <branch>` in a label is a claim to every
      # reader downstream — a requirement written `priority: claimed on x`
      # forged a planner in flight (verifier r6). Same rule as `pstatus`.
      case "$rprio" in normal | urgent | '') ;; *) rprio="unreadable" ;; esac
      rrank=1
      [ "$rprio" = "urgent" ] && rrank=0
      # A planning manager claims the requirement the way any manager claims
      # its item: `plan: <stem>` in a pushed workstream file. Same claims map,
      # same key, `abandoned` excluded, as plans at `claimed_on=`. Without it
      # the planning branch was invisible — no in-flight row, no slot, the
      # requirement offered again while its planner ran, and a planner that
      # parked `blocked` respawned. A plan or question of the same stem wins:
      # the claim resolves to it, in this order, at every resolution site
      # (joharness.sh, `for cand in`).
      rqclaimed=""
      if ! grep -qxF -- "$rs" <<<"$qc_item_stems"; then
        rqclaimed="$(awk -F'\t' -v s="$rs" \
          '$1 == s && $3 != "abandoned" { print $2; exit }' <<<"$claims")"
      fi
      [ -z "$rqclaimed" ] || rrank=$((rrank + 2))
      # `needs:` defers, `hold:` holds. Only vocabulary reaches the label:
      # the stems (cleaned) and the word `held`, never the reason (A3). A
      # stem absent from plans, questions and requirements is no blocker.
      rblock=""
      if [ -n "$rneeds" ]; then
        read -ra rneed_list <<<"${rneeds//,/ }"
        for n in "${rneed_list[@]}"; do
          n="$(stem "$n" | LC_ALL=C tr -cd 'A-Za-z0-9._\200-\377-')"
          { [ -n "$n" ] && [ "$n" != "none" ]; } || continue
          grep -qxF -- "$n" <<<"$qc_need_stems" &&
            rblock="${rblock:+${rblock}, }${n}"
        done
      fi
      rheld=""
      case "$rhold" in '' | [Nn][Oo][Nn][Ee]) ;; *) rheld=1 ;; esac
      { [ -z "$rblock" ] && [ -z "$rheld" ]; } || rrank=$((rrank + 4))
      rstate="UNPLANNED — decompose into plans"
      case "$rpartly" in
        '') ;;
        *,*) rstate="PARTLY PLANNED: clauses ${rpartly} unserved" ;;
        *) rstate="PARTLY PLANNED: clause ${rpartly} unserved" ;;
      esac
      printf '%s\t%s\t[%s, %s%s%s%s]\n' \
        "$rrank" "$rf" "${rprio:-normal}" "$rstate" \
        "${rheld:+, held}" "${rblock:+, blocked by: ${rblock}}" \
        "${rqclaimed:+, claimed on ${rqclaimed}}"
    done <<<"$reqs" | sort -t$'\t' -k1,1n -k2,2
  )"
fi
# The ones still free to plan. A claimed requirement is listed above — its
# row is where `dispatch` finds the planner in flight — but every sentence
# below that SENDS a session to planning reads this, or a second planner is
# told to start on a requirement the first one holds (verifier r4).
unplanned_free="$(grep -v -e 'claimed on ' -e ', blocked by:' -e ', held' \
  <<<"$unplanned" || :)"
if [ -n "$unplanned" ]; then
  printf 'Requirements without plans — planning outranks the plan queue:\n'
  rtotal=0
  while IFS=$'\t' read -r _ rf rlabel; do
    [ -n "$rf" ] || continue
    rtotal=$((rtotal + 1))
    [ "$rtotal" -le "$MAX_ENTRIES" ] || continue
    printf '  %s  %s\n' "$rf" "$rlabel"
  done <<<"$unplanned"
  [ "$rtotal" -le "$MAX_ENTRIES" ] ||
    printf '  (+%d more not shown)\n' "$((rtotal - MAX_ENTRIES))"
  printf '\n'
fi

# Fan-out instruction.
if [ -z "$plans" ]; then
  # Unplanned requirements first: planning outranks executing.
  if [ -n "$unplanned_free" ]; then
    qc_print_research
    printf '\nNo plans on %s. Entrypoint: plan the requirements above (issues\n' "$ref"
    printf 'still outrank). Default agent tier: sonnet (.agents/docs/agent-selection.md).\n'
    [ "$research_count" -eq 0 ] ||
      printf 'The open questions above are queue work too, after the planning.\n'
  elif [ "$research_count" -gt 0 ] || [ "$qc_research_unreadable" -gt 0 ]; then
    # NOT an edge.
    printf 'No plans on %s, but the queue is not empty:\n' "$ref"
    qc_print_research
    qc_warn_research_unreadable
    printf '\nEntrypoint: open GitHub issues first, then a question above —\n'
    printf 'settle it, graduate the answer, delete the file\n'
    printf '(.agents/docs/research.md). Agent field = tier to run it.\n'
  else
    # The edge: nothing to plan, nothing to take.
    printf 'No plans on %s — plan-queue edge reached: done. Entrypoint: open\n' "$ref"
    printf 'GitHub issues first; none = resume in-flight branch above, or ask\n'
    printf 'human. Default agent tier: sonnet (.agents/docs/agent-selection.md).\n'
  fi
  exit 0
fi

qc_unreadable=$(( $(printf '%s\n' "$plans" | grep -c . || :) -
                  $(printf '%s\n' "$rows"  | grep -c . || :) ))
[ "$qc_unreadable" -ge 0 ] || qc_unreadable=0
if [ "$qc_unreadable" -gt 0 ]; then
  printf '\n%d plan file(s) on %s could not be read — not counted as free,\n' \
    "$qc_unreadable" "$ref"
  printf 'and NOT an edge. A queue that cannot be read is not a queue that is\n'
  printf 'empty. Fix or delete them before treating this queue as exhausted.\n'
fi

# Said once, not marked per plan.
if [ "$qc_boundary" -eq 0 ]; then
  printf '\nProtocol boundary NOT read (./joharness.sh protocol-paths listed\n'
  printf 'nothing here), so no plan below is marked CORE ONLY. That is\n'
  printf 'this checkout, not the plans: a plan whose scope holds a core\n'
  printf 'path needs a human merge of its human/<stem> pull request, and\n'
  printf 'nothing checked.\n'
fi

# Display truncates; the free count below does not — a fan-out instruction
# computed from a truncated list would understate the parallelism.
total=0
while IFS=$'\t' read -r _ _ f label _; do
  [ -n "$f" ] || continue
  total=$((total + 1))
  [ "$total" -le "$MAX_ENTRIES" ] || continue
  printf '  %s  %s\n' "$f" "$label"
done <<<"$rows"
[ "$total" -le "$MAX_ENTRIES" ] ||
  printf '  (+%d more not shown; raise QUEUE_MAX_ENTRIES to list)\n' \
    "$((total - MAX_ENTRIES))"

qc_print_research

# A plan's declared scope, split: SC_X its exclusive paths, SC_S its shared
# ones with the `shared:` prefix (case-blind) and the blanks after it gone,
# each space-joined. Entries are comma-separated, surrounding blanks and
# trailing slashes gone, empty and `none` dropped. One read, then builtins:
# it runs per free plan and again per claim and per withheld item.
scope_split() {
  local raw l nx=0 ns=0 pre
  local -a parts=()
  SC_X=""; SC_S=""
  # Read by the plan pass when it listed the file; `%%` and a substring, as
  # `${var#*key}` is quadratic in bash.
  case "$plan_scopes" in
    *"${NL}${1}${TAB}"*)
      pre="${plan_scopes%%"${NL}${1}${TAB}"*}"
      raw="${plan_scopes:$((${#pre} + ${#1} + 2))}"; raw="${raw%%"${NL}"*}" ;;
    *) raw="$(git show "${ref}:$1" 2>/dev/null | field scope)" ;;
  esac
  IFS=, read -r -a parts <<<"$raw"
  for l in ${parts[@]+"${parts[@]}"}; do
    l="${l#"${l%%[![:space:]]*}"}"
    l="${l%"${l##*[![:space:]]}"}"
    while [ "${l%/}" != "$l" ]; do l="${l%/}"; done
    { [ -n "$l" ] && [ "$l" != none ]; } || continue
    case "$l" in
      [Ss][Hh][Aa][Rr][Ee][Dd]:*)
        l="${l#[Ss][Hh][Aa][Rr][Ee][Dd]:}"; l="${l#"${l%%[![:space:]]*}"}"
        if [ "$ns" -eq 0 ]; then SC_S="$l"; else SC_S="${SC_S} ${l}"; fi
        ns=$((ns + 1)) ;;
      *)
        if [ "$nx" -eq 0 ]; then SC_X="$l"; else SC_X="${SC_X} ${l}"; fi
        nx=$((nx + 1)) ;;
    esac
  done
}

free_count=0
free_list=""
free_names=()
free_tiers=()
free_scopes=()
free_shared=()
# Free = ranked free, then every unclaimed, unblocked CORE ONLY plan: a
# manager builds it too, its core edit in a human/<stem> pull request a human
# merges (.agents/docs/manager-reference.md, Human remainder). After the rest,
# so it joins a wave or a HOLD like any plan but never leads one.
free_rows="$(awk -F'\t' '$1 < 2' <<<"$rows"
  awk -F'\t' '$1 >= 2 && index($4, ", CORE ONLY: ") &&
    !index($4, "claimed on ") && !index($4, ", blocked by:")' <<<"$rows")"
while IFS=$'\t' read -r _ _ f label _; do
  [ -n "$f" ] || continue
  free_count=$((free_count + 1))
  # The last `agent: ` and the lower-case letters after it, as
  # `sed -n 's/.*agent: \([a-z]*\).*/\1/p'` read it; the letters spelled out,
  # a glob range following the locale's collation.
  tier=""
  case "$label" in *"agent: "*)
    tier="${label##*agent: }"
    tier="${tier%%[!abcdefghijklmnopqrstuvwxyz]*}" ;;
  esac
  free_list="${free_list:+${free_list}, }$(stem "$f") (${tier:-sonnet})"
  free_names+=("$(stem "$f")")
  free_tiers+=("${tier:-sonnet}")
  # Normalized: comma to space, surrounding blanks and trailing slashes gone.
  # Case-blind on the prefix: `Shared:x` spelled as an exclusive path would
  # match nothing real, so a capitalisation typo would read as MORE parallel
  # safety, not less.
  scope_split "$f"
  free_scopes+=("$SC_X")
  free_shared+=("$SC_S")
done <<<"$free_rows"

# Two path prefixes overlap when equal or one contains the other at a
# boundary; the path sets HIT. Word-splitting of the scope strings is the
# point here. A variable, never a print: these run per (free plan, claim)
# pair, and a `$(...)` around each was four subshells a pair.
scopes_overlap() {
  local a b
  for a in $1; do
    for b in $2; do
      case "$a" in "$b" | "$b"/*) HIT="$b"; return 0 ;; esac
      case "$b" in "$a"/*) HIT="$a"; return 0 ;; esac
    done
  done
  return 1
}

# Splits a wave unless the only thing two plans share is a path BOTH marked
# shared. The path in HIT, empty when false.
wave_split_hit() {
  HIT=""
  scopes_overlap "$1" "$3" && return 0
  scopes_overlap "$1" "$4" && return 0
  scopes_overlap "$2" "$3" && return 0
  return 1
}

# F1: a plan whose scope is ENTIRELY shared paths is scoped, not unscoped.
# Every overlap, space-joined, in HITS: a variable, as HIT is.
scopes_overlap_all() {
  local a b
  HITS=""
  for a in $1; do
    for b in $2; do
      case "$a" in "$b" | "$b"/*) HITS="${HITS:+${HITS} }$b"; continue ;; esac
      case "$b" in "$a"/*) HITS="${HITS:+${HITS} }$a" ;; esac
    done
  done
}

scoped_any=0
for s in "${free_scopes[@]:-}"; do [ -n "$s" ] && scoped_any=1; done
for s in "${free_shared[@]:-}"; do [ -n "$s" ] && scoped_any=1; done

# Under orchestrated only: which free plans collide with a plan a manager holds
# RIGHT NOW.
free_held=()
hold_lines=""
n_held=0
# Plans a READER outside this hook will not spawn this pass, passed in rather
# than re-derived.
free_withheld=()
n_withheld=0
wentry=""
wpath=""
wbranch=""
wscope=""
wshared=""
i=0
while [ "$i" -lt "${#free_names[@]}" ]; do
  free_held+=("0")
  case " ${QUEUE_WITHHELD:-} " in
    *" docs/plans/${free_names[$i]}.md@"* | *" docs/research/${free_names[$i]}.md@"*)
      free_withheld+=("1"); n_withheld=$((n_withheld + 1)) ;;
    *) free_withheld+=("0") ;;
  esac
  i=$((i + 1))
done
if [ "$free_count" -gt 0 ]; then
  while IFS=$'\t' read -r _ _ cf clabel _; do
    [ -n "$cf" ] || continue
    case "$clabel" in *'claimed on '*) ;; *) continue ;; esac
    cbranch="${clabel##*claimed on }"; cbranch="${cbranch%%,*}"; cbranch="${cbranch%%]*}"
    scope_split "$cf"
    cscope="$SC_X"
    cshared="$SC_S"
    [ -n "$cscope$cshared" ] || continue
    i=0
    while [ "$i" -lt "${#free_names[@]}" ]; do
      if wave_split_hit "${free_scopes[$i]:-}" "${free_shared[$i]:-}" \
                        "$cscope" "$cshared"; then
        hit="$HIT"
        hold_lines="${hold_lines}$(printf '  in flight: %s overlaps %s on %s (claimed on %s)' \
          "${free_names[$i]}" "$(stem "$cf")" "$hit" "$cbranch")"$'\n'
        # A hold behind a BLOCKED claim is released by `dispatch`: that plan
        # spawns, so it keeps its place in the partition and can still make a
        # conflicting peer wait.
        case " ${claim_blocked_pairs} " in
          *" $(stem "$cf")@${cbranch} "*) ;;
          *) [ "${free_held[$i]}" = "1" ] || [ "${free_withheld[$i]:-0}" = "1" ] ||
               n_held=$((n_held + 1))
             free_held[i]="1" ;;
        esac
      fi
      i=$((i + 1))
    done
  done <<<"$rows"

  # The withheld items are claims too, for the one purpose that matters here.
  for wentry in ${QUEUE_WITHHELD:-}; do
    wpath="${wentry%@*}"; wbranch="${wentry##*@}"
    # No `@` means no branch to name, so it is not one of these entries.
    case "$wentry" in *@*) ;; *) continue ;; esac
    [ -n "$wpath" ] || continue
    scope_split "$wpath"
    wscope="$SC_X"
    wshared="$SC_S"
    [ -n "$wscope$wshared" ] || continue
    i=0
    while [ "$i" -lt "${#free_names[@]}" ]; do
      # Never itself: a plan does not hold its own peers off its own paths.
      if [ "${free_withheld[$i]:-0}" != "1" ] &&
         wave_split_hit "${free_scopes[$i]:-}" "${free_shared[$i]:-}" \
                        "$wscope" "$wshared"; then
        hit="$HIT"
        hold_lines="${hold_lines}$(printf '  in flight: %s overlaps %s on %s (claimed on %s)' \
          "${free_names[$i]}" "$(stem "$wpath")" "$hit" "$wbranch")"$'\n'
        [ "${free_held[$i]}" = "1" ] || n_held=$((n_held + 1))
        free_held[i]="1"
      fi
      i=$((i + 1))
    done
  done
fi

if [ "$free_count" -ge 2 ] && [ "$scoped_any" = "1" ]; then
  # Greedy first-fit in queue order (urgent first): waves hold member
  # indices; a plan joins the first wave it conflicts with nobody in.
  waves=()
  wave_notes=()
  wave_shared=()
  unscoped=""
  i=0
  while [ "$i" -lt "$free_count" ]; do
    if [ "${free_held[$i]:-0}" = "1" ] || [ "${free_withheld[$i]:-0}" = "1" ]; then
      : # not spawned this pass — held behind work in flight, or withheld by
        # the reader that spawns — so not in the partition of what runs
    elif [ -z "${free_scopes[$i]}" ] && [ -z "${free_shared[$i]}" ]; then
      unscoped="${unscoped:+${unscoped}, }${free_names[$i]} (${free_tiers[$i]})"
    else
      placed=0
      first_hit=""
      w=0
      while [ "$w" -lt "${#waves[@]}" ]; do
        hit=""
        for m in ${waves[$w]}; do
          wave_split_hit "${free_scopes[$i]}" "${free_shared[$i]}" \
                  "${free_scopes[$m]}" "${free_shared[$m]}" &&
            { hit="${free_names[$m]} on ${HIT}"; break; }
          hit=""
        done
        if [ -z "$hit" ]; then
          # Joining is decided; now record any shared path this plan meets in
          # the wave, so the line can say what reconcile the parallelism costs.
          for m in ${waves[$w]}; do
            scopes_overlap_all "${free_shared[$i]}" "${free_shared[$m]}"
            for sh in $HITS; do
              case " ${wave_shared[$w]:-} " in
                *" $sh "*) ;;
                *) wave_shared[w]="${wave_shared[$w]:-}${wave_shared[$w]:+ }$sh" ;;
              esac
            done
          done
          waves[w]="${waves[$w]} $i"
          placed=1
          break
        fi
        [ -n "$first_hit" ] || first_hit="$hit"
        w=$((w + 1))
      done
      if [ "$placed" -eq 0 ]; then
        waves+=("$i")
        wave_notes+=("$first_hit")
      fi
    fi
    i=$((i + 1))
  done

  printf '\n%d free plans. Waves — parallel proven within a wave, except\n' \
    "$free_count"
  printf 'where a reconcile is named; across waves the conflict is named:\n'
  if [ "$n_held" -gt 0 ] || [ "$n_withheld" -gt 0 ]; then
    printf '(%d of them not partitioned' "$((n_held + n_withheld))"
    [ "$n_held" -eq 0 ] ||
      printf ': %d held behind work in flight' "$n_held"
    [ "$n_withheld" -eq 0 ] ||
      printf '%s %d already at the edge, past a retire commit' \
        "$([ "$n_held" -eq 0 ] && printf ':' || printf ',')" "$n_withheld"
    printf '. A plan\nthat does not run this pass cannot make another wait for it.)\n'
  fi
  # A header promising waves, followed by none, reads as output that broke off.
  [ "${#waves[@]}" -gt 0 ] ||
    printf '  none: nothing free is partitioned this pass.\n'
  w=0
  while [ "$w" -lt "${#waves[@]}" ]; do
    line=""
    for m in ${waves[$w]}; do
      line="${line:+${line}, }${free_names[$m]} (${free_tiers[$m]})"
    done
    sh_note=""
    [ -z "${wave_shared[$w]:-}" ] ||
      sh_note="; reconcile expected inside this wave on ${wave_shared[$w]}"
    if [ "$w" -eq 0 ] || [ -z "${wave_notes[$w]:-}" ]; then
      printf '  wave %d: %s%s\n' "$((w + 1))" "$line" "$sh_note"
    else
      printf '  wave %d: %s — overlaps %s%s\n' \
        "$((w + 1))" "$line" "${wave_notes[$w]}" "$sh_note"
    fi
    w=$((w + 1))
  done
  [ -z "$unscoped" ] ||
    printf '  unscoped, independence not provable: %s — declare scope: in\n  the plan file to join a wave.\n' \
      "$unscoped"
  [ -z "$unplanned_free" ] ||
    printf 'Plus one planning session for the UNPLANNED requirements above.\n'
elif [ "$free_count" -ge 2 ]; then
  printf '\n%d free plans = %d parallel sessions. Spawn one per plan, model = its\n' \
    "$free_count" "$free_count"
  printf 'tier: %s.\n' "$free_list"
  [ -z "$unplanned_free" ] ||
    printf 'Plus one planning session for the UNPLANNED requirements above.\n'
elif [ "$free_count" -eq 0 ] && [ -z "$unplanned_free" ] &&
     [ "$qc_unreadable" -eq 0 ] && [ "$research_count" -gt 0 ]; then
  # Every plan claimed or blocked, questions still open.
  printf '\nNo free plan, but %d open question(s) above — not the edge.\n' \
    "$research_count"
  printf 'Settling one is queue work, and a plan blocked on it goes free.\n'
  printf '\nEntrypoint: open GitHub issues first, then a question above.\n'
  printf 'Agent field = tier to run it; escalate fine, downgrade never\n'
  printf '(.agents/docs/agent-selection.md). Claimed plan: /who before touching.\n'
  exit 0
elif [ "$free_count" -eq 0 ] && [ -z "$unplanned_free" ] &&
     [ "$qc_unreadable" -eq 0 ]; then
  # The tail below ("top free plan above") would point at a plan that is not
  # free.
  printf '\nEdge reached: no free plan — every plan claimed or blocked.\n'
  exit 0
fi

# A free plan whose exclusive scope overlaps a CLAIMED plan's.
[ -z "$hold_lines" ] || printf '%s' "$hold_lines"

printf '\n'
# Static, deliberately.
printf 'Finishing outranks starting: edge work in the in-flight block above\n'
printf '(pull request open, or status review or done) comes before anything\n'
printf 'here. Another session LIVE on it? Not yours — /who, then pick below.\n\n'
if [ -n "$unplanned_free" ]; then
  printf 'Entrypoint: GitHub issues, then UNPLANNED requirements above (plan\n'
  printf 'first — outranks plans), then top free plan. Agent field = model\n'
else
  printf 'Entrypoint: open GitHub issues outrank plans — check first. Else\n'
  printf 'top free plan above. Agent field = model\n'
fi
printf 'tier to run it. Escalate tier or effort fine, downgrade never\n'
printf '(.agents/docs/agent-selection.md). Free = neither blocked nor claimed. Same\n'
printf 'wave = parallel proven, except a named reconcile which is a cost to\n'
printf 'accept, not a collision ruled out; no scope declared =\n'
printf 'independence assumed, not proven. Claimed plan: /who before touching.\n'
[ "$research_count" -eq 0 ] ||
  printf 'Open questions above rank beside the plans, same order: one may be\nthe oldest actionable thing here.\n'
exit 0
