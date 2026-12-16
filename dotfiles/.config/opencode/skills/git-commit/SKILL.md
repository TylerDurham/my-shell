---
name: git-commit
description: Create a Conventional Commit from the currently staged git changes. Use when the user asks to commit, or to write a commit message for their changes.
---

# git-commit

Commit the staged changes using plain `git` commands.

## Steps

1. Run `git status --short` and `git diff --staged` to see what is staged.
2. If nothing is staged, say so and stop. Do not stage files unless the user asks.
3. Choose a type: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore` or `revert`. Add a scope when one area is clearly affected.
4. Write an imperative subject line of at most 72 characters. Add a body only when the reason for the change is not obvious. Mark breaking changes with `!` and a `BREAKING CHANGE:` footer.
5. Commit with the message on stdin, so no editor opens:

   ```bash
   git commit -F - <<'MSG'
   <type>(<scope>): <description>
   MSG
   ```

6. Show the result of `git log --oneline -1`.

Do not push unless the user asks.
