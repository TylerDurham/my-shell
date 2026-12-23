---
name: gh-pull-request
description: Open a new GitHub pull request using the GitHub CLI. Use when the user asks to create a PR, open a pull request, or push a branch for review.
---

Open a new GitHub pull request using the `gh` CLI.

# Steps

1. **Verify prerequisites:**
   - Run `gh auth status` to confirm GitHub CLI is authenticated. If not, tell the user and stop.
   - Run `git branch --show-current` to get the current branch. If on `main` or `master`, warn the user and confirm they want to proceed (PRs should not come from the default branch).

2. **Check that the branch is pushed:**
   - Run `git rev-parse --abbrev-ref @{u} 2>/dev/null` to check if the branch has an upstream. If not, offer to push it with `git push -u origin <branch>`.
   - Run `git log --oneline @{u}..HEAD` to check for unpushed commits. If there are any, offer to push them with `git push`.

3. **Gather context for the PR description:**
   - Run `git log --oneline main..HEAD` (or `master..HEAD` if main doesn't exist) to see the commits in this branch.
   - Run `git diff main..HEAD --stat` to see a summary of changed files.

4. **Ask the user** for:
   - A PR title (suggest one based on the commits if the branch follows conventional naming)
   - A PR description (or offer to draft one from the commits and diff)
   - Whether to create as a draft (`--draft`) or ready for review
   - Whether to request reviewers or assign anyone

5. **Create the PR:**

```bash
gh pr create \
  --title "<title>" \
  --body "$(cat <<'EOF'
## Summary
<summary from commits>

## Changes
<key changes from diff>
EOF
)" \
  --base <base-branch> \
  --head <current-branch> \
  [--draft] \
  [--reviewer <user>] \
  [--assignee <user>]
```

   - Default `--base` to the repo's default branch (`gh repo view --json defaultBranchRef -q .defaultBranchRef.name`).
   - Use `--fill` if the user wants to accept all defaults without editing interactively.

6. **After creation**, show the PR URL from the output.

# Guidelines

- Do **not** use `--fill` unless the user explicitly asks for it — they should review the title and body.
- Do **not** push or create the PR without the user confirming the title and description.
- Keep the PR body concise: a short summary and bullet-pointed list of changes.
- If the branch has no commits ahead of the base branch, warn the user — there's nothing to review.
- If `gh` is not installed, tell the user to install it (`sudo apt install gh`, `brew install gh`, etc.) and stop.