
if [[ "$(sys-get-os)" == "nixos" ]]; then
  warn "No need to configure 'bash' on NixOs."
  exit 0
fi

TARGET="$HOME/.bashrc"
BACKUP="$TARGET.backup"

on_init() {
  info "initializing module '$(basename ${BASH_SOURCE[0]})'"
}

on_install() {
  info "installing module '$(basename "${BASH_SOURCE[0]}")'"
  debug "overwriting '$TARGET'..."
  if [[ -f "$TARGET"  ]]; then 
    debug "'$TARGET' exists... backing up to '$BACKUP'..."
    mv $TARGET $BACKUP
  fi
  echo "source ~/.local/share/my/shell/bash.rc.sh" > $TARGET
  
  # Copy the git-commit helper script into dotfiles
  my_src="/home/dtd/Projects/my-shell/dotfiles/bash/git-commit.sh"
  if [[ -f "$my_src" ]]; then
    cp "$my_src" "$HOME/dotfiles/bash/" || warn "Could not copy git-commit.sh to dotfiles/bash/"
  fi
}

on_uninstall() {
  info "uninstalling module '$(basename "${BASH_SOURCE[0]}")'"
  if [[ -f "$BACKUP" ]]; then
    debug "restoring '$TARGET' from '$BACKUP'..."
    mv $BACKUP $TARGET
  fi
}

on_completed() {
  info "'$(basename ${BASH_SOURCE[0]})' completed!"
}

