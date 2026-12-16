#!/usr/bin/env bash

on_init() {
  # The git-commit skill is stored in ~/dotfiles/git-commit/skill-creator/
  # It provides a script in ~/.local/share/my/bin/git-commit
  
  mkdir -p "$MY_BIN_DIR"
  
  # Create the main git-commit script that will be called by users
  if [[ ! -f "$MY_BIN_DIR/git-commit" ]]; then
    cat > "$MY_BIN_DIR/git-commit" << 'BASH'
#!/usr/bin/env bash

git_commit() {
  MY_BIN_DIR="${MY_BIN_DIR:-$HOME/.local/share/my/bin}"
  
  # Check we're in a git repo
  if ! git rev-parse --git-dir >/dev/null 2>&1; then
    echo "ERROR: Not in a git repository. Please run this from inside a git project."
    return 1
  fi
  
  # Show staged files
  echo ""
  echo "=== Staged Changes ==="
  if git diff --staged | head -c 500; then
    echo ""
    echo "(Truncated to first 500 chars of output)"
  else
    echo "No differences shown (file was created, not modified)"
  fi
  
  # Create draft commit message using git-commit.sh script
  GIT_MSG_FILE="${GIT_MSG_FILE:-$HOME/.git-msg}"
  
  # Get list of staged files for message context
  STAGED_FILES=$(git diff --cached --name-status)
  
  if [[ -z "$STAGED_FILES" ]]; then
    echo "No staged changes to commit. Please add files with: git add <files>"
    exit 1
  fi
  
  # Create a draft message in neovim
  local msg=$(mktemp ~/.git-commit-draft.XXXXXX)
  
  {
    echo "# Draft commit message"
    echo ""
    echo "## Staged Files:"
    echo "$STAGED_FILES" | while read -r line; do
      if [[ "$line" =~ ^[[:space:]]*[amdrD][[:space:]]+(.+)$ ]]; then
        local type="${BASH_REMATCH[1]}"
        # Trim leading whitespace for filename
        echo "$type"
      fi
    done
    echo ""
    echo "Commit message draft (edit in neovim):"
    echo "feat: Add feature support"
    echo ""
  } > "$msg"
  
  echo ""
  # Create nvim config for this file  
  echo 'set filetype=gitcommit' > "${msg}.nvimrc.tmp"
  
  # Open in neovim with the draft
  local nvim_path="${NEOVIM_PATH:-$(command -v nvim 2>/dev/null || command -v neovim 2>/dev/null)}"
  
  if [[ -z "$nvim_path" ]] || ! command -v "$nvim_path" >/dev/null 2>&1; then
    echo "ERROR: neovim not found in PATH. Install it or adjust NEOVIM_PATH."
    exit 1
  fi
  
  echo ""
  echo "Opening draft commit message in neovim at: $msg"
  
  # Use 'edit' + quit so we still show the message even after editing
  export GIT_COMMIT_DRAFT="$msg"
  "$nvim_path" "$msg" &
  
  # Give it a moment to start
  sleep 0.1
  
  echo ""
  echo "Type :wq in neovim to save and commit, then press Ctrl+C here (or use the skill with GitCommit=true env)."
}

main() {
  git_commit "$@"
}

# Export for subshell sourcing
export -f git_commit
export -f main
