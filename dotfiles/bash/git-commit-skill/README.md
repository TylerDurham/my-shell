# Git Commit Skill

A neovim-based git commit message helper that:

1. Shows staged changes with `git diff --staged`
2. Creates a draft commit message using conventional commits format (feat:, fix:, docs:, etc.)
3. Opens in neovim for editing
4. Commits automatically when you save (`:wq`)

## Usage

The skill provides a function `run_git_commit()` that can be called from bash scripts or manually sourced.

### Quick start

```bash
# From any terminal (assuming the dotfiles are installed/sourced)
source ~/.local/share/my/bin/git-commit.sh
run_git_commit
```

Or if it's already in your shell:

```bash
git-commit  # equivalent to run_git_commit()
```

## How It Works

1. **Check git repository**: Runs `git rev-parse` to verify you're in a git repo
2. **Staged changes**: Runs `git diff --staged` and shows output
3. **Draft creation**: Creates `/tmp/git-commit-msg-$$` with context about staged files
4. **Opens neovim**: Calls the installed neovim path (from NEOVIM_PATH env or PATH lookup)
5. **On save**: Reads the commit message file and runs `git commit -m "..."`

## Files Created/Modified

| File | Purpose |
|------|---------|
| `/tmp/git-commit-msg-$$` | The draft commit message (temp, auto-deleted on next use) |
| `~/.git-msg` | Persistent location for the latest message if you want review outside neovim |
| `.nvim.conf.*` | Temporary nvim config for better gitcommit filetype |

## Environment Variables

| Variable | Default | Description |
|---|---|---|
| `MY_BIN_DIR` | `~/.local/share/my/bin` | Where scripts are stored |
| `GIT_MSG_FILE` | `~/.git-msg` | Where the commit message draft is written |
| `NEOVIM_PATH` | First match in PATH (or '') | Specific path to neovim installer |

## Test Files

Test cases for evaluating this skill live at:

```
/home/dtd/git-commit/skill-creator/evals/
├── simple-add/              # Simple file addition test
│   ├── prompt.md
│   ├── case.yaml
│   └── eval_metadata.json
├── file-deletion/           # File deletion handling
├── multi-file-change/       # Multiple files committed together
├── no-staged-changes/       # Edge case: empty staging area
```

## Installation

The skill is installed via your `.config/my/install` or `./install -s git-commit.sh` command, which copies this bash helper to `~/.local/share/my/bin/git-commit.sh`. Then source it and call `run_git_commit`.

Once installed, you can run:

```bash
git-commit  # opens neovim with staged changes draft
```

Or simply use `run_git_commit()` directly in any script/sourced file.

## Conventional Commits Prefixes

The skill uses standard conventional commits format. See [conventionalcommits.org](https://www.conventionalcommits.org/) for details. Common prefixes:

- **feat:** = new feature
- **fix:** = bug fix  
- **docs:** = documentation
- **style:** = formatting, whitespace
- **refactor:** = code restructuring
- **perf:** = performance improvements
- **test:** = adding tests
- **chore:** = maintenance tasks
- **build:** = build system changes
- **ci:** = CI/CD configuration

See SKILL.md for more details on format rules and breaking change notation.

## Limitations

- Works only from inside git repositories
- Requires staged files (use `git add` first)
- Needs neovim installed
- Uses standard `.gitignore` to filter build artifacts, node_modules, etc.

## Troubleshooting

If the skill doesn't open neovim:

```bash
# Check neovim is available
which nvim || which neovim

# Set explicit path if needed  
export NEOVIM_PATH="/usr/bin/nvim"
source ~/.local/share/my/bin/git-commit
run_git_commit
```
