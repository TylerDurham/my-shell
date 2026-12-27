---
name: gh-pr-close
description: Close an open pull request without merging it, optionally with a comment explaining why. Use when the user asks to close, abandon or drop a PR.
argument-hint: "[number] [--delete-branch] [reason]"
disable-model-invocation: true
allowed-tools: Bash(git status:*), Bash(git fetch:*), Bash(git log:*), Bash(gh pr view:*), Bash(gh pr close:*)
---

Close a PR without merging. Ask once before closing.

Arguments: $ARGUMENTS

- `number` picks the PR. The default is the current branch's PR.
- `--delete-branch` also deletes the branch, locally and on GitHub. By default it is kept.
- Everything else is the reason, posted as a comment.

## Steps

1. Read the PR:

   ```bash
   gh pr view [number] --json number,title,state,headRefName,baseRefName,commits,url
   git status --short --branch
   ```

   If there is no PR, or it is already merged or closed, say so and stop.

2. If `--delete-branch` was given, refuse to delete the repo's default branch, `dev`, `develop`, `next` or `staging`. Run `git fetch origin`, then `git log --oneline origin/<head>..<head>` to find local commits that were never pushed.

3. Show one short summary: PR number and title, the reason if any, and whether the branch is kept or deleted. If it will be deleted, say how many commits are unmerged and list any that exist only locally. Ask the user to confirm, and wait for the answer.

4. Close it. Escape any single quote in the reason as `'\''`.

   ```bash
   gh pr close <number> [--comment '<reason>'] [--delete-branch]
   ```

5. Report the URL and whether the branch still exists. A closed PR can be reopened with `gh pr reopen <number>` while its branch exists.
