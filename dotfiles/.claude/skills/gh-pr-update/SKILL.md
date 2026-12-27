---
name: gh-pr-update
description: Push new commits to the current branch's open pull request and refresh its title and description to match. Use when the user asks to update a PR, or to push more work to one.
argument-hint: "[context]"
allowed-tools: Bash(git status:*), Bash(git fetch:*), Bash(git log:*), Bash(git diff:*), Bash(git push origin HEAD), Bash(gh pr view:*), Bash(gh pr edit:*)
---

Bring the open PR up to date with the local branch. Do not ask for confirmation.

Arguments: $ARGUMENTS (optional context for the description)

## Steps

1. Read the PR:

   ```bash
   gh pr view --json number,state,title,body,baseRefName,url
   ```

   If there is no PR, or it is merged or closed, say so and stop. Suggest `gh-pr-open` if there is unmerged work.

2. Gather the state:

   ```bash
   git fetch origin
   git status --short --branch
   git log --reverse --format='%h %s%n%b' origin/<base>..HEAD
   git diff --stat origin/<base>...HEAD
   ```

   If there are uncommitted changes, mention that they are not included and suggest `git-commit`.

3. Push unpushed commits with `git push origin HEAD`. If it is rejected because the remote has other commits, report that and stop. Never force-push.

4. Compare the title and body with the full set of commits. Edit only what is now wrong or missing:

   - Keep the wording, extra sections, links, `Closes #` lines and ticked boxes that are already there.
   - Keep the title a Conventional Commit line of at most 72 characters. Change it only if it no longer describes the PR.
   - If both are still accurate, skip step 5.

5. Save the edit, sending the complete body:

   Escape any single quote in the title as `'\''`.

   ```bash
   gh pr edit <number> --title '<title>' --body-file - <<'EOF'
   <full body>
   EOF
   ```

6. Report the commits pushed, what changed in the title or description, and the URL. Next step: `gh-pr-merge`.
