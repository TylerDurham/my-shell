---
name: gh-issue-open
description: Open a well-formed GitHub issue in the current repo. Use when the user asks to file, open or create an issue, bug report or feature request.
argument-hint: "<description> [--label <label>] [--assignee <user>]"
allowed-tools: Bash(gh issue create:*), Bash(gh issue list:*), Bash(gh label list:*), Bash(git log:*)
---

Open a GitHub issue. Do not ask for confirmation.

Arguments: $ARGUMENTS

- `--label <label>` (may repeat) and `--assignee <user>` are passed to `gh`.
- Everything else is the description. If it is missing, ask for it.

## Steps

1. Check for an existing issue and gather context:

   ```bash
   gh issue list --state open --search '<keywords>' --limit 5
   git log --oneline -10
   ```

   If an open issue clearly covers the same thing, show it and stop. If a label was given, check it exists with `gh label list`; leave it out and say so if it does not.

2. Write the title: `<type>(<scope>): <summary>`, imperative, at most 72 characters, no full stop. The type is `fix` for something broken, otherwise `feat`, `docs`, `refactor`, `perf` or `chore`. Omit the scope if it is broad.

3. Write the body from what the user said and what the repo shows. Do not invent details such as versions or steps; leave out what is unknown.

   ```
   ## Summary

   <1 to 3 sentences: what this is and why it matters>

   ## Details

   <bugs: steps to reproduce, expected and actual behaviour>
   <everything else: what should change>

   ## Acceptance criteria

   - [ ] <specific and testable>
   ```

4. Create it:

   Escape any single quote in the title as `'\''`.

   ```bash
   gh issue create --title '<title>' [--label '<label>'] [--assignee '<user>'] --body-file - <<'EOF'
   <body>
   EOF
   ```

5. Report the issue URL and number. Next step: `git-branch`; passing the number to `git-commit` later closes the issue.
