# Harness

Caveman file: every line loads into every session, so rules only. Why lives in
`.agents/docs/` — read there before fighting a rule. Style, Status quo (past = git
log): [`.agents/docs/caveman.md`](../../.agents/docs/caveman.md). Contested terms have
ONE spelling: [`.agents/docs/glossary.md`](../../.agents/docs/glossary.md); `ci` fails on the others. Untrusted text: `.agents/docs/trust.md`.

## Loop

1. **Orient.** Hook prints handover state. Names a workstream file for this branch?
   That is your job: read it whole, go to 4. Compacted? Re-read THIS file and your
   role command, not only the workstream file. Before saying what is done, read
   the branch's merged pull requests.
2. **Pick.** Role routing only: prompt names `/manager <item>` = manager of that
   ONE item (`.claude/commands/manager.md`); prompt names `/keeper` = keeper
   (`.claude/commands/keeper.md`); otherwise `/start`. The role command owns the
   picking. One role per session: work your role command does not own (a
   clerk pass, another item's plan or fix) = `create_session` for that role,
   never here, never a subagent standing in for it; workers and verifiers
   serve your own item. A human typing that role's command here (`/clerk`)
   orders the spawn, not the work. NOTHING builds unplanned —
   decompose into a plan first (`.agents/docs/plans.md`); exceptions: copy or sync task, `plan: fast`
   (`.agents/docs/plans.md`, Fast lane). Plan's `agent` tier binds (`.agents/docs/agent-selection.md`).
   Boundary: no commit to a core path (`./joharness.sh protocol-paths`) outside a
   `human/<stem>` branch whose pull request a human merges (manager only,
   `.claude/commands/manager.md` §2).
3. **Claim.** Branch from fresh-fetched `origin/main` (`git fetch origin main && git
   checkout -b <branch> origin/main`), never local `main`. Pushed branch = shared:
   behind or wrong base = merge `origin/main` in; never `push -f`/`--force` (`--force-with-lease`
   only in orchestrate GUARD, release), never `checkout -B` over it. Write
   `docs/handover/<workstream>.md`. Push NOW — no push, no claim. Overlap? `/who`; only `RUNNING` = taken.
4. **Build.** Research first: every plan or issue claim is a hypothesis until
   checked against code. `INDEX.md` in a folder you work in: read it before grepping; a folder your branch creates = `/map <folders>` (`finish` asks). `./joharness.sh feedback <path>` on files you will touch.
   Design question open? Settle it, record it, THEN code. Does a branch own a
   file? Diff against merge base, never read the tree. Consumer product work
   opens no non-`.md` file under `joharness.sh`, `.agents/harness/`,
   `.agents/scripts/`, `.agents/env/`: read `.md` docs and command output. Anchor
   points there = anchor wrong. Exempt: canonical, sync or upgrade task, verifier.
5. **Verify.** All green or not done: `./joharness.sh ci` and `./joharness.sh verify`,
   before the pull request. Trust counted numbers, never written ones. Red outside the
   diff = one paired run on `origin/main` (`.agents/docs/product.md`, Measuring a head).
   Edge review always, depth by plan tier, plus `.claude/agents/verifier.md` at the branch's tier,
   findings tagged `(verifier)`, in the workstream file's `## Review` as
   `- rN: text (fixed|wontfix: why|no change)`, same commit as the fix; clean pass =
   one line. `./joharness.sh review` prints depth and record state.
   Fix undoes an earlier fix? Stop patching; research step at raised tier
   (`.agents/docs/agent-selection.md`, review churn). Test for a fix must FAIL
   without it. Tree holds still while your verifier lives (`.agents/docs/subagents.md`).
   Measured number names the command and when. NEVER skip, disable or
   quarantine a test to get green. NEVER kick CI. Background command = tool's
   `run_in_background`, never `&`/`setsid`/`nohup` (dies unseen, wakes nobody);
   bound it; never `pgrep -f` a pattern your own command line carries.
6. **Hand over.** Workstream file updated in SAME commit as code, before ending
   any unfinished turn. `/handover` writes it.
7. **Finish.** PR, merge to `main` yourself — own PR only (opened by this
   session, or handed to it). Merge when ALL hold:
   - GitHub checks green on head. `JOHARNESS_CHECKS=local` in the environment
     (never the conf), or head's latest `lint` check run concluded `skipped`
     = merge only on `JOHARNESS_CHECKS=local ./joharness.sh finish` printing
     `finish: pass (ci and verify ran here…)` (`.agents/docs/consumer-repos.md`,
     "Local checks"). A skipped `lint` check is never green;
   - branch 0 behind fresh-fetched `origin/main`, measured right before
     `merge_pull_request`, HEAD = pushed head: `git fetch origin main` (fails, or
     `finish` exits 75 `UNMEASURED` = retry, never merge), then
     `git merge-base --is-ancestor origin/main HEAD`: non-zero = behind =
     reconcile first (`.agents/docs/product.md`, "Conflict at finish"); base
     outruns `finish` = draft the PR and block (`.claude/commands/manager.md` §4);
   - `./joharness.sh verify` green when the diff touches non-`*.md` files under
     `joharness.sh`, `.agents/harness/`, `.agents/env/`, `.agents/scripts/` —
     unless this head's checks verified the selected layer (read the run; a
     skipped layer proves nothing);
   - `./joharness.sh finish` green (consumer harness sync: skipped, below);
   - edge review recorded; no unresolved human review thread;
   - PR lacks label `human-review` (read labels at merge time).

   Consumer repo, harness sync pull request (diff = canonical's files only):
   NEVER run `finish` — no full run there. Where step 7 asks for it, `./joharness.sh ci` and `verify` green
   on the pushed head stand in; every other condition holds.

   Merge-commit method only. Human veto = revert. PR body carries the command
   that recovers its workstream file. LAST commit before the PR opens deletes
   the workstream file and done plan file (+ requirement file when last
   plan), trailer `Outcome: shipped|no-op`; keepers go to `AGENTS.md` or
   `docs/` first. Never delete branches (`git push --delete` is human-only).
   Merge button not yours? Retire and record review BEFORE asking the human.
   Infrastructure state is re-checked every time, never inherited. One item
   per session.
   Harness commands never call the GitHub API; sessions use the GitHub MCP server, git stays git.
   Left open, not done or not filed = route it before the PR opens, cited on its body line (`.agents/docs/leftover.md`); body-only = lost.

## Decide alone

- Implementation yours, interface signatures not. Scope change too big to ratify
  alone? Decide, write down, flag for human; do not stop.
- Block ONLY for a reason your role command allows (a manager: `.claude/commands/manager.md`
  §3); each is in the one list dispatch accepts, `joharness.sh:block_reason_ok`. Block =
  `status: blocked`, `next:` = `<reason>: <question>`, push, exit; never wait in session.
  Not `defect:`? Also ask on GitHub: the question, then `human-review` (items:
  `.claude/commands/manager.md` §3); answer and release: `.agents/docs/orchestrated.md`,
  A human's answer.
- Consumer repo: no harness upkeep in a session holding product work; a sync
  opens its own pull request (`.agents/docs/consumer-repos.md`).

## Handover

- Shape `.agents/docs/handover/TEMPLATE.md`, protocol `.agents/docs/handover.md`;
  only what git cannot tell. Copy, sync, clerk or retro task: no workstream file.
