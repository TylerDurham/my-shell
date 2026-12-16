#!/usr/bin/env bash
set -euE

# git-commit-main - Main git commit message helper script
# Usage: source this; run_git_commit()
# OR: dotfiles/bash/bash.sh

MY_BIN_DIR="${MY_BIN_DIR:-$HOME/.local/share/my/bin}"
GIT_MSG_FILE="${GIT_MSG_FILE:-$HOME/.git-msg}"
NEOVIM_PATH="${NEOVIM_PATH:-$(command -v nvim 2>/dev/null || command -v neovim 2>/dev/null)}"

# Export environment variables so they're available to subprocesses
export MY_BIN_DIR GIT_MSG_FILE NEOVIM_PATH

run_git_commit() {
  git_repo_status() {
    if ! git rev-parse --git-dir >/dev/null 2>&1; then
      echo "Not in a git repository"
      return 1
    fi
    return 0
  }
  
  show_staged_diff() {
    git diff --staged 2>/dev/null | head -c 500 || true
    if [[ $(git diff --cached --name-only | wc -l) -eq 0 ]]; then
      echo "No staged changes to commit"
    fi
  }
  
  create_draft_message() {
    local draft_file="/tmp/git-commit-msg-$$"
    
    {
      cat
      echo ""
      echo "=== Draft Commit Message ==="
      git diff --cached --name-status
      echo ""
      echo "Edit this in neovim. Save (:wq) to commit automatically."
    } > "$draft_file.tmp"
    
    # Copy draft file
    cp "$draft_file.tmp" "$draft_file"
  }
  
  open_neovim() {
    if [[ -z "$NEOVIM_PATH" ]] || ! command -v "$NEOVIM_PATH" >/dev/null 2>&1; then
      echo "neovim not found. Install it or set NEOVIM_PATH."
      return 1
    fi
    
    # Create a temporary nvim config for git-commit buffer
    local nvim_config="/tmp/git-commit-nvim-${$$}"
    {
      echo '"git-commit-draft"'
      echo 'set filetype=gitcommit'
      echo 'set bufhidden=hide'
      echo 'set fileformat=unix'
      echo 'filetype plugin indent on'
    } > "$nvim_config"
    
    exec $NEOVIM_PATH -c 'source '"$nvim_config"'' "$draft_file" --curwin
  }
  
  main() {
    git_repo_status || {
      echo "ERROR: Not in a git repository."
      return 1
    }
    
    echo ""
    if git diff --staged >/dev/null 2>&1; then
      echo "=== Staged Changes ==="
      show_staged_diff
      echo ""
      
      # Create draft message  
      create_draft_message
      
      # Open in neovim
      open_neovim
      
      echo ""
      echo "Git commit helper ready. Edit the file in neovim and save (:wq) to see git diff again."
    else
      echo "No staged changes detected. Please stage files with: git add <files>"
    fi
  }
  
  main "$@"
}

# Export for use when sourced
export -f run_git_commit
