#!/usr/bin/env bash

packages=(
  bubblewrap
  gh
  golang
  gopls
  just
  lazygit
  lsd
  neovim
  nodejs
  npm
  prettier
  python3
  python3-black
  python3-isort
  ripgrep
  stow
  stylua
  tree
  tree-sitter
  uv
  zoxide
  zsh
)

on_init() {
  info "initializing module '$(basename "${BASH_SOURCE[0]}")'"
}

on_install() {
  info "installing module '$(basename "${BASH_SOURCE[0]}")'"
  
  # Add GitHub CLI repository
  debug "Adding GitHub CLI repository..."
  sudo mkdir -p -m 755 /etc/apt/keyrings
  out=$(curl -fsSL https://cli.github.com/packages/pubring.gpg | sudo gpg --dearmor --yes -o /etc/apt/keyrings/githubcli.gpg)
  curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | sudo tee /etc/apt/keyrings/githubcli.gpg >/dev/null
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli.gpg] https://cli.github.com/packages stable main" | sudo tee /etc/apt/sources.list.d/github-cli.list >/dev/null
  
  # Add Yarn repository
  debug "Adding Yarn repository..."
  curl -fsSL https://dl.yarnpkg.com/debian/pubkey.gpg | sudo tee /etc/apt/keyrings/yarn.gpg >/dev/null
  echo "deb [signed-by=/etc/apt/keyrings/yarn.gpg] https://dl.yarnpkg.com/debian/ stable main" | sudo tee /etc/apt/sources.list.d/yarn.list >/dev/null
  
  # Add NodeSource repository
  debug "Adding NodeSource repository..."
  curl -fsSL https://deb.nodesource.com/setup_22.x | sudo -E bash -
  
  sudo apt update
  
  for package in "${packages[@]}"; do
    if ! check-package "$package"; then
      info "installing package '$package'..."
      sudo apt install --yes --no-install-recommends "$package"
    else
      warn "package '$package' already installed... skipping"
    fi
  done
}

on_uninstall() {
  info "uninstalling module '$(basename "${BASH_SOURCE[0]}")'"
  for package in "${packages[@]}"; do
    if check-package "$package"; then
      sudo apt remove --purge --yes "$package"
    else
      warn "package '$package' is not installed... skipping"
    fi
  done
}

on_completed() {
  info "module '$(basename $module)' completed!"
}