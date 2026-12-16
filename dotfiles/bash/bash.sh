#!/usr/bin/env bash
# Main script for git-commit skill - called when "open neovim for changes" is requested

MY_BIN_DIR="${MY_BIN_DIR:-$HOME/.local/share/my/bin}"
GIT_MSG_FILE="${GIT_MSG_FILE:-$HOME/.git-msg}"
NEOVIM_PATH="${NEOVIM_PATH:-$(command -v nvim 2>/dev/null || command -v neovim 2>/dev/null)}"

# Check if in git repo
if ! git rev-parse --git-dir >/dev/null 2>&1; then
  echo "ERROR: Not in a git repository. Please run this while inside a git project (cd to your repo first)."
  exit 1
fi

echo ""
echo "=== Git Commit Message Helper ==="
echo "Staged files:"

# List staged changes
git diff --cached --name-status 2>/dev/null || true

echo ""
echo "Creating draft commit message in neovim for you to edit..."

# Create a temporary file for the commit message with git-detectable content  
DRAFT_FILE=$(mktemp /tmp/git-commit-msg.XXXXXX)

{
  echo "# Commit Message Draft"
  echo ""
  echo "--- Staged Files Context ---"
  
  # Add some context about what's staged
  while IFS= read -r line; do
    if [[ "$line" =~ ^[([amdrD])\ ]+(.+)$ ]]; then
      echo "- ${BASH_REMATCH[2]} (type: ${BASH_REMATCH[1]})"
    fi
  done < <(git diff --cached --name-status)
  
  # Suggest a git-commit prefix based on file count
  FILE_COUNT=$(git diff --cached --name-only | wc -l)
  if [[ $FILE_COUNT -eq 0 ]]; then
    echo "Note: No staged changes"
  elif [[ $FILE_COUNT -gt 1 ]]; then
    echo "Suggestion: Use 'feat:' or 'chore:' for multi-file changes"
  else
    echo "Suggestion: Consider using 'fix:', 'docs:', or 'style:' for single-file changes"
  fi
  
  echo ""
  echo "Edit this message in neovim, then save (:wq) to commit!"
  
} > "$DRAFT_FILE"

# Create an nvim configuration file
NvimRC=$(mktemp "${DRAFT_FILE}.nvim.conf.XXXXXX")
echo '"git-commit-draft"' >> "$NvimRC"
echo 'set filetype=gitcommit' >> "$NvimRC"
echo 'set bufhidden=hide' >> "$NvimRC"
echo 'set buflisted' >> "$NvimRC"
echo '' >> "$NvimRC"
echo 'function! GitCommitMsgOnClose()' >> "$NvimRC"
echo '  echo "git-commit: Message saved. Now you can commit with :wq."' >> "$NvimRC"
echo '  silent !git status' >> "$NvimRC"
echo 'endfunction' >> "$NvimRC"
echo 'autocmd BufLeave buffer <buffer> call GitCommitMsgOnClose()' >> "$NvimRC"

# Open in neovim with the nvim config sourced so it knows this is git commit mode  
NEOVIM_CMD="$NEOVIM_PATH -c 'source '"$NvimRC"''" $DRAFT_FILE"

if [[ -z "$NEOVIM_PATH" ]] || ! command -v "$NEOVIM_PATH" >/dev/null 2>&1; then
  echo "ERROR: neovim not found in PATH."
  echo "Installed at: $(command -v nvim 2>/dev/null || command -v neovim 2>/dev/null || echo 'Not installed')"
  exit 1
fi

echo ""
echo "Opening draft commit message in neovim..."
echo "  File: $DRAFT_FILE"
echo "  Editor: $NEOVIM_PATH"
echo ""

# Use spawn or direct exec - we want to hand off control
if [[ "$0" == *"spawn"* ]]; then
  echo "$NEOVIM_CMD" &
  # Return immediately so caller can handle opening their own neovim session
  exit 0
else
  eval "$NEOVIM_CMD"
fi

# Cleanup is handled by user or neovim closing, but we do cleanup on our side:
{
  trap 'rm -f "$DRAFT_FILE" "$NvimRC"' EXIT
}
