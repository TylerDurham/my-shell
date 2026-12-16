#!/usr/bin/env bash

# Installer module: generates the 'git-commit' command in $MY_BIN_DIR.
# An existing 'git-commit' there is left untouched.
on_init() {
  local target="$MY_BIN_DIR/git-commit"
  [[ -e "$target" ]] && return 0

  mkdir -p "$MY_BIN_DIR"
  cat > "$target" << 'BASH'
#!/usr/bin/env bash

#  Review staged changes and write the commit message in neovim.
#
#  Saving a message commits; quitting with an empty one aborts. Any arguments
#  are passed through to 'git commit'. Set NEOVIM_PATH to override the editor.

set -uo pipefail

if ! git rev-parse --git-dir >/dev/null 2>&1; then
  echo "ERROR: Not in a git repository." >&2
  exit 1
fi

if git diff --cached --quiet; then
  echo "No staged changes to commit. Stage files with: git add <files>" >&2
  exit 1
fi

nvim_path="${NEOVIM_PATH:-$(command -v nvim || command -v neovim)}"
if [[ -z "$nvim_path" ]] || ! command -v "$nvim_path" >/dev/null 2>&1; then
  echo "ERROR: neovim not found. Install it or set NEOVIM_PATH." >&2
  exit 1
fi

# git lists the staged files in the message template and runs the editor via
# the shell, hence the quoting.
GIT_EDITOR="$(printf '%q' "$nvim_path")" exec git commit "$@"
BASH
  chmod +x "$target"
}
