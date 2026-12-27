---
name: git-branch
description: Create and switch to a new branch named <type>/<description>, based on the up-to-date default branch. Use when the user asks for a new branch or wants to start a feature, fix or other piece of work.
argument-hint: "[type] <description> [--from-current]"
allowed-tools: Bash(git status:*), Bash(git branch:*), Bash(git fetch:*), Bash(git switch:*), Bash(git log:*), Bash(git diff:*), Bash(git ls-remote:*), Bash(git symbolic-ref:*), Bash(gh repo view:*)
---

Create a branch and switch to it. Do not ask for confirmation.

Arguments: $ARGUMENTS

- `type` is optional: `feat`, `fix`, `docs`, `refactor`, `perf`, `test`, `build`, `ci` or `chore`.
- `--from-current` bases the branch on the current one instead of the default branch.
- If there is no description, derive one from the uncommitted changes. If there are none, ask what the work is.

## Name

`<type>/<description>`, for example `feat/tmux-popup` or `fix/rip-disc-audio`.

- Infer the type from the description if it was not given.
- Lowercase, words joined by hyphens, about 2 to 5 words. Start with the area if it is clear.
- No parentheses or other characters that need quoting in a shell.

## Steps

1. Find the default branch with `gh repo view --json defaultBranchRef -q .defaultBranchRef.name`. If that fails, use `git symbolic-ref --short refs/remotes/origin/HEAD` without the `origin/` prefix.

2. Look at the current state:

   ```bash
   git fetch origin <default>
   git status --short --branch
   git log --oneline origin/<default>..HEAD
   ```

3. Check that the name is free. If either command prints anything, tell the user and stop.

   ```bash
   git branch --list '<name>'
   git ls-remote --heads origin '<name>'
   ```

4. Create the branch:

   - With `--from-current`, or when on the default branch with unpushed commits: `git switch -c <name>`
   - Otherwise: `git switch --no-track -c <name> origin/<default>`

   Uncommitted changes come along. If git refuses because they would be overwritten, report that and stop. Do not stash or discard anything.

5. Report the new branch, its base, and any changes or unpushed commits that came along. Next step: `git-commit`.
