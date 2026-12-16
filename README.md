```
 ███╗   ███╗██╗   ██╗     ███████╗██╗  ██╗███████╗██╗     ██╗     
 ████╗ ████║╚██╗ ██╔╝     ██╔════╝██║  ██║██╔════╝██║     ██║     
 ██╔████╔██║ ╚████╔╝█████╗███████╗███████║█████╗  ██║     ██║     
 ██║╚██╔╝██║  ╚██╔╝ ╚════╝╚════██║██╔══██║██╔══╝  ██║     ██║     
 ██║ ╚═╝ ██║   ██║        ███████║██║  ██║███████╗███████╗███████╗
 ╚═╝     ╚═╝   ╚═╝        ╚══════╝╚═╝  ╚═╝╚══════╝╚══════╝╚══════╝
```

<div align="center">
  <img src="media/terminal.png" width="200"/>
  <img src="media/neovim.png" width="200"/>
 </div>

Personal dotfiles for Bash, Zsh, tmux, and Ghostty — designed to work across macOS, Arch Linux, Ubuntu, Fedora, and NixOS. Uses [GNU Stow](https://www.gnu.org/software/stow/) to symlink files into `$HOME` and a modular installer that can set up or revert everything in one command.

## Quick Start

```bash
git clone <repo-url> ~/Projects/my-shell
cd ~/Projects/my-shell
./install          # install everything
./install -r       # uninstall and revert to backups
./install -s       # choose which modules to run
```

`./install` detects your OS and runs the matching installer in `install.d/<os>/` (currently `macos` and `arch`, which also covers CachyOS, EndeavourOS and Manjaro). That installer runs each of its modules: packages, directories, Git, Bash, Zsh, and stowing the dotfiles. With `-r`, modules are undone in reverse order.

## Binaries

- fzf
- stow
- neovim
- vim
- zoxide
- starship
- git
- lsd
- ripgrep
- tree
- zsh

### OpenCode / AI Tooling

This repo is configured for [OpenCode](https://opencode.ai), an open-source AI coding agent. It sets up:

- **Model**: `qwen-3-8-fast` as the default, pointing to a self-hosted Ollama-compatible endpoint at `https://llm.snork.co/v1`. Additional Qwen variants (`qwen-3-5-think`, `qwen-3-5-fast`, `qwen-3-5-precise`) are available for different inference trade-offs.
- **Warming & caching**: Model outputs are cached with per-model TTLs to reduce latency and cost.
- **Custom skills**: A personal `git-commit` skill that creates conventional commits from staged changes.
- **Claude Code skills** under `dotfiles/.claude/skills/<name>/SKILL.md`: user-facing task definitions (e.g., `file-header`, `cc`, `gh-issue`) that can be invoked as `/<name>` in Claude Code.

Configuration lives in:
- `dotfiles/.config/opencode/opencode.json` (models, tokens, warming)
- `dotfiles/.config/opencode/cli.json` (UI theme/animation)
- `dotfiles/.claude/settings.json` (session overrides like fullscreen dark theme)

To use local inference, place your API token in `~/.env/AI_API_TOKEN.env` and adjust the `baseURL` in `opencode.json`. If you prefer a different model provider, edit the `snork` section to point elsewhere.

### Arch/CachyOS

- yay
