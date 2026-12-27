---
name: git-sync
description: Update the local default branch from the remote and clean up local branches whose work is already merged. Use when the user asks to sync, pull the latest default branch, or tidy up old branches.
allowed-tools: Bash(git status:*), Bash(git fetch:*), Bash(git merge --ff-only:*), Bash(git branch:*), Bash(git for-each-ref:*), Bash(git log:*), Bash(git switch:*), Bash(git symbolic-ref:*), Bash(gh repo view:*), Bash(gh pr list:*)
---

Update the default branch, then offer to delete merged local branches. Ask before deleting.

## Steps

1. Find the default branch with `gh repo view --json defaultBranchRef -q .defaultBranchRef.name`. If that fails, use `git symbolic-ref --short refs/remotes/origin/HEAD` without the `origin/` prefix.

2. Fetch, then see where things stand:

   ```bash
   git fetch --prune origin
   git status --short --branch
   ```

3. Fast-forward the local default branch:

   - On the default branch: `git merge --ff-only origin/<default>`
   - On another branch: `git fetch origin <default>:<default>`

   If it cannot fast-forward, report how the two differ and skip this step. Do not merge, rebase or reset.

4. Find merged branches. Squash merges do not show up in `git branch --merged`, so check the PRs too:

   ```bash
   git branch --merged origin/<default>
   git for-each-ref refs/heads --format='%(refname:short) %(objectname)'
   gh pr list --state merged --limit 200 --json number,headRefName,headRefOid -q '.[] | "\(.headRefName) \(.headRefOid) #\(.number)"'
   ```

   A branch can be deleted if either is true:

   - **Merged**: `git branch --merged` lists it.
   - **Squash-merged**: its name *and* its full commit hash both match a merged PR. If only the name matches, it has other commits: keep it and mention it.

   Never include the default branch, `dev`, `develop`, `next` or `staging`.

5. If there are none, say so. Otherwise list each branch with its reason and ask the user which to delete. Wait for the answer.

6. Delete only the approved branches: `git branch -d <name>` for merged ones, `git branch -D <name>` for squash-merged ones. If the current branch is one of them, run `git switch <default>` first. Do not delete remote branches.

7. Report the default branch's latest commit and what was deleted. Next step: `git-branch`.
