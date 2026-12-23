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

- **Model**: `local-mlx/qwen-4` as the default, pointing to a self-hosted MLX endpoint at `https://mlx.snork.co/v1`. Also available: `qwen-3-8-q4km`, `deepseek-4-1-flash`, `glm-5-3-flash` (MLX), and `qwen-3-8`, `qwen-3-5` (Ollama). Variants are selected with `#`: `#think` turns reasoning on, and `#precise` lowers the temperature.
- **Warming & caching**: Model outputs are cached with per-model TTLs to reduce latency and cost.
- **Skills** under `dotfiles/.config/opencode/skills/`:
  - `git-branch` — create a new branch with conventional naming (`<type>(<scope>)/<description>`)
  - `git-commit` — create a conventional commit from staged changes
  - `git-tag` — bump the semantic version and tag a release (`major`, `minor`, or `patch`)
  - `gh-pr-open` — open a GitHub pull request using the `gh` CLI
  - `gh-pr-merge` — approve and merge an existing PR (squash/rebase/merge)
- **Agent**: `github-workflow` — a subagent that orchestrates the full GitHub lifecycle (branch → commit → push → PR → merge → tag) and shows repo status with suggested next steps.

Configuration lives in:
- `dotfiles/.config/opencode/opencode.json` (models, providers, warming)
- `dotfiles/.config/opencode/cli.json` (UI theme/animation)
- `dotfiles/.config/opencode/agents/github-workflow.md` (GitHub workflow agent)
- `dotfiles/.claude/settings.json` (session overrides like fullscreen dark theme)

### AI Secrets (`gen-ai-env`)

API tokens for the self-hosted LLM endpoints are pulled from [1Password](https://1password.com/) by the `gen-ai-env` script (`dotfiles/.local/share/my/bin/gen-ai-env`). Run it once after a fresh install:

```bash
op signin          # if not already authenticated
gen-ai-env
```

It writes `~/.env/ai.env` (chmod `600`), sources it in the current shell, validates both tokens by hitting each endpoint's `/v1/models`, and appends `source ~/.env/ai.env` to `~/.zshrc` so it loads on every new shell.

| Environment Variable | 1Password Path |
|---|---|
| `AI_OLLAMA_TOKEN` | `op://Homelab/ollama-client-config/credential` |
| `AI_OLLAMA_URL` | `op://Homelab/ollama-client-config/url` |
| `AI_MLX_TOKEN` | `op://Homelab/mlx-client-config/credential` |
| `AI_MLX_URL` | `op://Homelab/mlx-client-config/url` |

To regenerate (e.g., after rotating a token in 1Password), just run `gen-ai-env` again — the file is overwritten in place.

### Arch/CachyOS

- yay
