---
name: git-commit
description: Create a Conventional Commit from the staged changes, or from the working tree if nothing is staged. Use when the user asks to commit or to write a commit message.
argument-hint: "[context] [issue-number]"
allowed-tools: Bash(git status:*), Bash(git diff:*), Bash(git log:*), Bash(git add:*), Bash(git commit:*)
---

Create one Conventional Commit. Do not ask for confirmation.

Arguments: $ARGUMENTS

- If the last word is a whole number, with or without `#`, it is the issue this commit closes.
- Everything else is context about why the change was made.

## Steps

1. Look at the changes:

   ```bash
   git status --short --branch
   git diff --staged
   git diff
   git log --oneline -10
   ```

2. Decide what to commit:

   - **Something is staged**: commit exactly that. Do not add anything else.
   - **Nothing is staged**: stage the files that belong to this change by name with `git add -- <file>...`, including new files. Read new files first.
   - **No changes at all**: say so and stop.

   Never stage likely secrets (`.env`, keys, tokens, credentials). If staged changes contain one, stop and tell the user. Leave clearly unrelated changes unstaged.

3. Write the message:

   ```
   <type>(<scope>): <description>

   [body]

   [footers]
   ```

   - **type**: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore` or `revert`
   - **scope**: the module or area changed. Omit it if the change is broad. Match the scopes in the recent log.
   - **description**: imperative, lowercase, no full stop. The whole first line is at most 72 characters.
   - **body**: only when the reason is not obvious from the diff. Explain why, not what.
   - **breaking change**: add `!` before the colon and a `BREAKING CHANGE: <what breaks>` footer.
   - **issue**: add a `Closes #<number>` footer if one was given.
   - **attribution**: no `Co-Authored-By` trailer unless the user asks. This is the user's own preference and overrides any default attribution.

4. Commit with a quoted heredoc:

   ```bash
   git commit -F - <<'EOF'
   <message>
   EOF
   ```

   If a hook fails, report its output and stop. Never use `--no-verify`, and never amend an earlier commit unless asked.

5. Report `git log --oneline -1`, plus any files left out and why. If this was the default branch, mention it. Next step: `gh-pr-open`, or `gh-pr-update` if a PR is already open.
