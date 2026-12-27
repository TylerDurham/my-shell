---
name: gh-pr-merge
description: Merge an existing open pull request after checking that it is ready, then update the local default branch. Use when the user asks to merge a PR.
argument-hint: "[number] [--squash|--merge|--rebase] [--keep-branch]"
disable-model-invocation: true
allowed-tools: Bash(git status:*), Bash(git fetch:*), Bash(git log:*), Bash(git branch:*), Bash(git switch:*), Bash(git merge --ff-only:*), Bash(gh repo view:*), Bash(gh pr view:*), Bash(gh pr merge:*)
---

Merge an open PR. Ask once before merging.

Arguments: $ARGUMENTS

- `number` picks the PR. The default is the current branch's PR.
- `--squash` (default), `--merge` or `--rebase` picks the method.
- `--keep-branch` keeps the branch. By default it is deleted after the merge.

## Steps

1. Read the PR and the local state:

   ```bash
   gh pr view [number] --json number,title,state,isDraft,mergeable,mergeStateStatus,reviewDecision,statusCheckRollup,baseRefName,headRefName,headRefOid,url
   git fetch origin
   git status --short --branch
   ```

   If `mergeable` is `UNKNOWN`, wait a few seconds and read it again.

2. Stop and explain if any of these is true. Do not work around them, and never use `--admin`.

   - There is no PR (suggest `gh-pr-open`), or it is already merged or closed.
   - It is a draft.
   - `mergeable` is `CONFLICTING`.
   - `reviewDecision` is `CHANGES_REQUESTED` or `REVIEW_REQUIRED`.
   - A check has failed.
   - The PR's branch is the current one and has unpushed commits (suggest `gh-pr-update`).

   Do not approve the PR; GitHub does not allow approving your own.

3. Decide whether to delete the branch. Always keep the repo's default branch, `dev`, `develop`, `next` and `staging`.

4. Show one short summary: PR number and title, base branch, method, whether the branch will be deleted, and any checks still pending or uncommitted local changes. Ask the user to confirm, and wait for the answer.

5. Merge exactly the commit that was checked:

   Escape any single quote in the title as `'\''`.

   ```bash
   gh pr merge <number> --squash --match-head-commit <headRefOid> --subject '<title> (#<number>)' [--delete-branch]
   ```

   For `--merge` or `--rebase`, use that flag and leave out `--subject`.

6. Read `gh pr view <number> --json state,mergeCommit`. If the state is not `MERGED`, for example because a merge queue is in use, say so and stop.

7. If the PR's branch was the current one, end up on an updated base branch: `git switch <base>` if not already there, then `git fetch origin` and `git merge --ff-only origin/<base>`. If git refuses, report it and leave things as they are.

8. Report the merge commit, the URL, and the current branch. Next step: `git-sync` to tidy up, or `git-tag` to release.
