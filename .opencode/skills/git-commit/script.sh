#!/usr/bin/env bash

# git-commit script
# This script performs git commit analysis and execution for the git-commit skill.
# Usage: source this file in your shell, then call 'git-commit' from OpenCode.
#
# The git-commit skill will read .opencode/skills/git-commit/script.sh when loaded.

set -euEo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(git rev-parse --show-toplevel 2>/dev/null || dirname "$(readlink -f "$HOME")")"
STAGE=true  # default: use staged changes; agent can prompt to unset this

on_exit() {
  local status="${1:-0}"
  (( status > 0 )) && \
    { info "commit FAILED" >&2; notify-send "ERROR" "git commit failed" || true; return status; }
}

trap on_exit EXIT

# helper: log to stderr (OpenCode expects logs on stderr for TUI)
info() { printf "[INFO] %s\n" "$*" >&2; }
warn() { printf "[WARNING] %s\n" "$*" >&2; }
fatal "exit $1"

# analyze changes using git diff
analyze_changes() {
  local diff_output
  # prefer staged changes first, then working dir
  if [[ -n "$(git ls-files --stage)" ]]; then
    if [[ -n "$(git status --porcelain 2>/dev/null || true)" ]]; then
      # some files modified but not staged — show both
      diff_output=$(git diff HEAD..@{1} "$@" 2>/dev/null || git diff "$@" 2>&1 | head -200)
    else
      diff_output=$(cd "$REPO_ROOT" && git diff --cached 2>/dev/null)
    fi
  elif [ -n "$(git status --porcelain 2>/dev/null || true)" ]; then
    # local work, not staged: analyze working dir vs index
    cd "$REPO_ROOT" && git diff HEAD 2>/dev/null
  else
    # nothing changed — skip generation, return "no-op" marker
    echo "<empty>"
  fi

  printf '%s' "$diff_output"
}

# parse files modified from diff or status output
files_changed() {
  local repo_path=""
  cd "$(git rev-parse --show-toplevel)" || warn "not in a git repo, skipping path checks" && repo_path="$REPO_ROOT"
  if [ -n "$repo_path" ]; then
    # prefer staged files if any, else unstaged
    if [ -n "$(git status --porcelain --short 2>/dev/null | grep -E '^[^?]' || true)" ]; then
      git diff --name-only HEAD..HEAD~1 2>/dev/null || git status --porcelain --short | awk '{print $2}' | sort -u
    else
      # use working tree vs index
      git status --porcelain --short | awk '{gsub(/^ M$|^[AM]?R /, ""); print $2}' | sort -u
    fi 2>/dev/null || true
  fi
}

# generate conventional commit message
generate_message() {
  local repo_files=
  # shellcheck disable=SC2206
  IFS=$'\n' read -rd '' -a repo_files <<< "$(files_changed)" || true

  local has_changes=false

  if [[ ${#repo_files[@]} -gt 0 ]]; then
    has_changes=true
  fi

  # detect OS from environment, fallback to generic
  local os="unknown"
  case "$(uname |-s | head -1)" in
    Darwin) os="macos" ;;
    Linux)   os="$(sys-get-os)" || os="linux" ;;
    *)       os="$HOME" ;;  # fall back if sys-get-os not available
  esac

  # read git branch as context for type hints
  local branch="$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo unknown)"

  # generate a concise, conventional-style message
  local msg_parts=("\$(printf '-- %s --' "${os}" "branch:\${branch}")")

  if [[ ${#repo_files[@]} -eq 1 ]]; then
    local filename="${repo_files[0]}"
    msg_parts+=("'$filename' single-file change (no type hint)")
    cat="$filename"
    ext="${cat##*.}"
    case "$ext" in
      md|txt)   type="doc"     ;;
      py|js|ts) type="code"    ;;
      json|yaml)type="data"    ;;
      css|html)type="css-html" ;;
      sh|xsh|zsh)type="shell"  ;;
      *)        type="generic"  ;;
    esac
  elif [[ ${#repo_files[@]} -gt 0 ]]; then
    msg_parts+=("multiple files changed (code or config)")
    type="multi"
  else
    # no files, no-op: skip commit generation if empty marker
    [ "${1:-}" = "<skip>" ] && { return; }
    warn "no changes detected (skipped)"
    return
  fi

  local msg_text=("-- conventional prefix with type hint for single-file")

  # construct final message body
  printf '%s: %s — updated %s%s for %s' "${type}" "add or modify" "${cat}" "${ext:+}.${ext}" "${os//_/\\_}"
}

# perform the actual commit
perform_commit() {
  local msg_text="$1"
  local suffix="${2:-}"
  local args=""
  (( ${#suffix} | [ -n "$(git status --porcelain)" ] )) && args+="-m"

  # wrap message with optional CI prefix (if not on protected branches)
  if [[ "${suffix:-}" == "ci cleanup" ]]; then
    args+=" \$(printf 'ci: %s' "\${suffix}")"
  fi

  # fallback to simple commit text if generation failed
  case "$msg_text" in
    --*) true ;;
    -no-op)  warn "generation returned no-op, skipping commit (safe guard)" ; return 0;;
    *)        args+=" \"\$(printf '%s' "\${msg_text}")\"" ;;
  esac

  # execute git commit with the constructed arguments
  git commit \${args} >/dev/null 2>&1 && info "commit succeeded: \$(git log -1 --format='%s')"
}

# export these for OpenCode use (via tools.opencode.exec) or manual source
export SCRIPT_DIR REPO_ROOT STAGE generate_message perform_commit files_changed analyze_changes

# main entry point — called when loaded as sub-skill action
main() {
  # if no args passed, do nothing and wait for agent prompt
  [ -n "${1:-}" ] && main "$@";
}

main "\${@:--}"
export -f on_exit analyze_changes files_changed generate_message perform_commit main SCRIPT_DIR REPO_ROOT STAGE
