# git-commit Skill

Wraps a typical workflow into the agent by: analyzing staged or committed changes with `git diff`, generating conventional commit messages that summarize the modifications, and committing them using a CLI wrapper. This skill is useful for rapid, reproducible commits across different codebases without repeating the same analysis every time. The prompt asks questions like "which files changed?", "what are the key modifications?", and "generate a concise, semantic version message".

## Example Usage

```text
git-commit
# The agent reads staged changes (or current working directory if not staged),
# analyzes them, generates a commit message, executes:
#   git commit "<generated-message>"  # or -m for multi-line
# and reports back the result.
```

### Custom Invocation

To add extra context to the generated commit message:

```text
git-commit --message-suffix "ci cleanup"  # appends to the conventional prefix
git-commit --branch-check true           # fails if not on main/develop branch
```

## Notes

- This skill is intended for personal use within your dotfiles repo and compatible repos.
- It relies on your shell environment having `git` in `$PATH`.
- The commit is local first; push can be added as a subcommand if desired.
