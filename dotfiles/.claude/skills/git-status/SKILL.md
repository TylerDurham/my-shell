---
name: git-status
description: Show where the current branch stands (changes, unpushed commits, PR, checks) and suggest the next workflow step. Use when the user asks for repo status, "where am I", or "what's next".
allowed-tools: Bash(git status:*), Bash(git log:*), Bash(git fetch:*), Bash(git symbolic-ref:*), Bash(gh repo view:*), Bash(gh pr view:*)
---

Report the state of the current branch and suggest one next step. Change nothing.

## Steps

1. Find the default branch:

   ```bash
   gh repo view --json defaultBranchRef -q .defaultBranchRef.name
   ```

   If that fails, use `git symbolic-ref --short refs/remotes/origin/HEAD` without the `origin/` prefix.

2. Gather the state. If a command fails, say what is unknown and carry on.

   ```bash
   git fetch --quiet origin
   git status --short --branch
   git log --oneline origin/<default>..HEAD
   gh pr view --json number,title,state,isDraft,mergeable,reviewDecision,statusCheckRollup,url
   ```

   `gh pr view` failing with "no pull requests found" just means there is no PR yet.

3. Report in at most six lines: branch, uncommitted changes, unpushed commits, PR and its checks.

4. Suggest the first row that matches:

   | State | Suggest |
   |---|---|
   | On the default branch with uncommitted changes | `git-branch`, or `git-commit` to commit there directly |
   | On the default branch, clean | `git-sync` if behind, otherwise `git-branch` |
   | Uncommitted changes | `git-commit` |
   | PR merged or closed | `git-sync` |
   | Commits, but no PR | `gh-pr-open` |
   | PR open, with unpushed commits | `gh-pr-update` |
   | PR open, with failing checks or conflicts | Fix those first; name them |
   | PR open and ready | `gh-pr-merge` |

Do not run the suggested skill unless the user asks.
