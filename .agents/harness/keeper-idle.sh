#!/usr/bin/env bash
#
# keeper-idle.sh - has any head moved since the keeper last started an
# orchestrator? Run by `.claude/commands/keeper.md` step 3, right before every
# start, from origin/main's copy in a checkout that may be old.
#
# Prints one line: `quiet since <UTC>` (an hour before that start: what the
# issues are read from), or `start: <why>`. On `start` it records the digest of
# every head on `fleet-stop`, in a line the readers there skip. A digest, not
# commit dates: dates miss an old commit pushed late, a force push and a
# deleted head. Any doubt prints `start`: a wrong skip stops the fleet unseen,
# a wrong start costs one short session.
set -u

# A run's end this old starts one anyway: clocked roles come due, and a pause
# lifted in the environment moves no head.
MAX_AGE=21600

heads="$(git ls-remote --heads origin)" || heads=""
[ -n "$heads" ] || { echo 'start: heads unread'; exit 0; }
heads="$(grep -v 'refs/heads/fleet-stop$' <<<"$heads" | git hash-object --stdin)"
git fetch -q origin fleet-stop || { echo 'start: no record'; exit 0; }

# Newest first, down to the heads the last start saw: a run that began after
# them and ended, nothing since. Prints <verdict> <seen at> <ended at>.
rec="$(git log --format='%ct %s' -200 FETCH_HEAD | awk -v heads="$heads" '
  $2 == "keeper:" && $3 == "heads" { seen = 1; at = $1; same = ($4 == heads); exit }
  $2 != "fleet:" || $3 !~ /^(held|released|stopped|notified)$/ { next }
  !kind { kind = $3; id = $4; end = $1 }
  $3 == "held" && $4 == id { began = 1 }
  END { print (!seen ? "unseen" : !same ? "moved" : kind != "released" || !began ? "unended" : "same"), at + 0, end + 0 }')"
read -r why at end <<<"$rec"
[ "$why" != same ] || [ $(($(date +%s) - end)) -lt "$MAX_AGE" ] || why=old

if [ "$why" = same ]; then
  at=$((at - 3600))
  echo "quiet since $(date -u -d "@$at" +%FT%TZ 2>/dev/null || date -u -r "$at" +%FT%TZ)"
  exit 0
fi
# Its own identity: a checkout may hold none. The `&&` stays: an empty $c
# deletes the branch.
c="$(git -c user.name=keeper -c user.email=keeper@localhost \
  commit-tree 'FETCH_HEAD^{tree}' -p FETCH_HEAD -m "keeper: heads $heads")" &&
  git push -q origin "$c:refs/heads/fleet-stop"
echo "start: $why"
