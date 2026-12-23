---
description: Approve and merge an existing pull request for the current branch. Use after a PR has been opened, to approve it and merge into the base branch.
disable-model-invocation: true
argument-hint: "[--squash|--rebase|--merge] [--delete-branch] [--base <branch>]"
allowed-tools: Bash(git branch:*), Bash(git status:*), Bash(git push:*), Bash(gh pr view:*), Bash(gh pr review:*), Bash(gh pr merge:*), Bash(gh repo view:*)
---

## Arguments

Parse `$ARGUMENTS`:
- `--squash` / `--rebase` / `--merge` — merge strategy (default: `--squash`)
- `--delete-branch` — delete the remote branch after merge (default: yes)
- `--base <branch>` — target branch (default: repo's default branch)

## Context

- Repo: !`gh repo view --json nameWithOwner,defaultBranchRef -q .nameWithOwner + " " + .defaultBranchRef.name`
- Current branch: !`git branch --show-current`

## Steps

### 1 — Guard rails

- If the current branch is `master` or `main`, print an error and stop — you can't merge into the base from the base.
- Determine the base branch: use the `--base` argument if provided; otherwise use the repo's default branch.

### 2 — Find the PR for the current branch

```bash
gh pr view --json number,state,reviewDecision -q '.number'
```

- If no PR exists, tell the user to create one first (with `/gh-pr-open`) and stop.
- If the PR is already merged or closed, tell the user and stop.

### 3 — Approve the PR

```bash
gh pr review --approve
```

### 4 — Merge the PR

```bash
gh pr merge --squash [--delete-branch]
```

Use the merge strategy from arguments (default: `--squash`). Include `--delete-branch` unless the user opted out.

After merge, print the PR URL and remind the user:
`Run git checkout <base-branch> && git pull`