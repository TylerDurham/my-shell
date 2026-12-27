---
name: gh-pr-open
description: Push the current branch and open a GitHub pull request for it, with a title and description drafted from its commits. Use when the user asks to open or create a PR, or to put a branch up for review.
argument-hint: "[--draft] [--base <branch>] [context]"
allowed-tools: Bash(git status:*), Bash(git fetch:*), Bash(git log:*), Bash(git diff:*), Bash(git push -u origin HEAD), Bash(git symbolic-ref:*), Bash(gh repo view:*), Bash(gh pr view:*), Bash(gh pr create:*)
---

Push the branch and open a PR. Do not ask for confirmation.

Arguments: $ARGUMENTS

- `--draft` opens it as a draft.
- `--base <branch>` sets the target. The default is the repo's default branch.
- Everything else is context for the description.

## Steps

1. Find the default branch with `gh repo view --json defaultBranchRef -q .defaultBranchRef.name`. If that fails, use `git symbolic-ref --short refs/remotes/origin/HEAD` without the `origin/` prefix.

2. Gather the state:

   ```bash
   git fetch origin <base>
   git status --short --branch
   git log --reverse --format='%h %s%n%b' origin/<base>..HEAD
   git diff --stat origin/<base>...HEAD
   gh pr view --json number,state,url
   ```

   Read `git diff origin/<base>...HEAD` too if the commits do not explain the change.

3. Stop and tell the user if:

   - this is the default branch: suggest `git-branch`
   - there are no commits ahead of the base: suggest `git-commit`
   - an open PR already exists: show its URL and suggest `gh-pr-update`

   Uncommitted changes do not block the PR, but mention that they are not in it.

4. Write the title as a Conventional Commit line, at most 72 characters. With one commit, use its subject. With several, summarise them under the main type and scope. This becomes the squash commit message.

5. Write the body:

   ```
   ## Summary

   <1 to 3 bullets: what changed and why>

   ## Changes

   <bullets for the notable changes>

   ## Test plan

   - [ ] <a check that fits this change>
   ```

   Tick a check only if it was actually run. Add `Closes #<number>` if a commit or the user names an issue. Add no "Generated with" line or other attribution unless the user asks; this is the user's own preference and overrides any default attribution.

6. Push and create it. If the push is rejected, report it and stop. Never force-push.

   Escape any single quote in the title as `'\''`.

   ```bash
   git push -u origin HEAD
   gh pr create --base '<base>' --title '<title>' [--draft] --body-file - <<'EOF'
   <body>
   EOF
   ```

7. Report the PR title and URL. Next step: `gh-pr-merge`, or `gh-pr-update` after more commits.
