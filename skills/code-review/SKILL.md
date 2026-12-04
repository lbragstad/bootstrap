---
name: code-review
description: Review a code change. Use when asked to review a GitHub pull request, a GitLab merge request, a commit, or a branch. Also use it to check whether review comments were addressed, walk a change commit by commit, or write review comments.
---

# Code review

Review code changes with a structured, commit-by-commit pass. The change can
be a GitHub pull request, a GitLab merge request, a local commit, or a local
branch. The goal is a review that is evidence-based (verified in code, not in
the author's replies),
anchored to lines and CI links, and explicit about severity: blocker, nit, or
follow-up.

## Pick the source (do this first)

Determine what the user gave you, then pick one client:

| User gives | Client | Diff command |
|------------|--------|---------------|
| GitHub pull request link or number | `gh` | `gh pr diff <n>` |
| GitLab merge request link or number | `glab` | `glab mr diff <n>` |
| Local commit SHA | none (git only) | `git show <sha>` |
| Local branch | none (git only) | `git diff <base>...<branch>` |

Rules:

1. For a pull request or merge request, use the client's diff command for the
   file list, hunks and line anchors. It returns exactly the merge-base diff
   that the web UI shows.
2. For a local commit or branch, use only git. Do not call `gh` or `glab`.
3. Check out into a tmp worktree only when the review needs to build, test or
   read files: `git worktree add /tmp/review-<id> FETCH_HEAD` (for a pull
   request or merge request) or the commit/branch directly.
4. For a local branch, find the merge base first: `git merge-base <base>
   <branch>`. Then diff with three dots from that base.
5. Never diff the head against the base branch tip by hand. A two-dot diff
   against the tip includes changes the base gained after the branch point,
   and reports them as reverse changes in the change under review.

## Procedure

### 1. Frame the review

- List every commit oldest-first with a one-line summary. This is the shared
  agenda for the walk-through.
- If this is a re-review, first verify every earlier review comment against
  the current code. Do not trust the author's replies — check the diff. Report
  a comment-by-comment status table: fixed / answered with data / not
  addressed.
- Cross-check the change description against the final code: which tests or
  modules moved where, how they run, cleanup behavior. If later commits made
  the description stale, ask the author to update it.

### 2. Walk each commit, oldest first

For a single commit, this section applies once. For a series, verify before
judging:

- **Faithful moves.** If a commit moves code, diff the moved block against its
  source. The only changes should be the stated ones. Flag silent behavior
  changes.
- **Lock and parallelism analysis.** For test code: which shared resources
  does the test touch (things bound by name, global state, files, ports)?
  Does it hold the matching lock, or does it run alone, or does it need
  neither? Verify the lock list covers everything bound *by name* — remember
  names can be built dynamically and hide from a grep audit.
- **Cleanup ordering.** Is cleanup deferred or registered *before* the thing
  it cleans up is created? Is it idempotent on the failure path? Does setup
  undo its own partial work? Does defer order (LIFO) and `t.Cleanup` vs
  `defer` ordering match the comment's claim?
- **Error handling.** Ignored return values, shadowed variables (a `:=`
  inside an `if` or closure that swallows the outer error), error checks
  missing before destructive actions.
- **Comments.** Stale wording after a move ("serial", references to deleted
  functions or tests in other suites), duplicated comment lines, defensive
  code (extra locks, retries) with no comment stating why it exists.
- **Signatures.** Redundant parameters and return values: a `t` used only for
  logging plus a count the caller only compares to zero is two mechanisms
  doing one job.
- **Dead code.** Ask forward: "is X redundant now, and is it removed later?"
  Track whether a later commit in the series removes it.

### 3. Track hazards across the series

- If a hazard (leaked state, destructive bug) is fixed only in a later commit,
  note the window: which intermediate commits carry it, and does the series
  land atomically (or squash)?
- Transient duplication (add-then-remove across two commits) is fine when the
  commit message announces it. Orphaned comments and unannounced mess get a
  light comment.
- Prefer small commits, under ~500 lines, cut along clean seams. Say so when
  the series achieves it.

### 4. Weigh the cost of fixes, not just correctness

- Restoring shared state is ideal, but some fixes are expensive to apply —
  slow rollouts, long rebuilds, minutes of setup. Judge whether the fix's
  cost is justified, and check whether the commit that makes the change
  accounts for that cost (e.g. waits for a slow step, or overlaps it with
  other work).
- For run-time claims, demand numbers: before/after timings, CI links. Praise
  commits that quantify ("92s became 13 min because...").
- Recognize when a fix commit "pays for" an earlier correctness commit and
  review the pair together.

### 5. Write the comments

Style rules:

- Short and concrete, anchored to a line number or a CI link.
- Mark severity explicitly: blockers first, then `nit:` prefixed items, and
  say "can fix in a follow up" for pre-existing or non-blocking issues.
- Pre-existing issues in moved code get flagged, especially when the moving
  commit already edits that block — cheap fix in a natural place. New code
  gets direct comments.
- Ask questions when uncertain ("Will this need the lock if...?"), state
  confidence when sure.
- Give positive feedback on good naming, good comments, and well-cut commits.
- Note risks to watch ("if we see flaky failures later, this is the suspect")
  rather than blocking on them.

### 6. Close the review

End with a consolidated verdict:

1. Blockers (if any).
2. Non-blocking nits with file:line.
3. External follow-ups (other repos, tickets) and whether they are filed.
4. Asks for the author (e.g. update a stale change description).

## Review checklist (quick form)

- [ ] Diff and line anchors taken from the client (`gh`/`glab`) or git, not a hand-made diff
- [ ] Earlier comments verified in code, not just in replies
- [ ] Commit list built, walking oldest-first
- [ ] Moved code diffed against source; no silent changes
- [ ] Locks / parallelism / alone-run mode justified per test
- [ ] Cleanup registered before creation, idempotent, ordered right
- [ ] No ignored errors, no shadowed error variables
- [ ] Comments match the new reality; defensive code justified in place
- [ ] Dead code removed or tracked to a later commit
- [ ] Change description matches the final tree
- [ ] Timings quantified where claimed
- [ ] Verdict: blockers / nits / follow-ups / asks
