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
- **Skills**: shared with Claude Code, see [Workflow Skills](#workflow-skills).
- **Agent**: `github-workflow` — a subagent that orchestrates the full GitHub lifecycle (branch → commit → push → PR → merge → tag) and shows repo status with suggested next steps.

Configuration lives in:
- `dotfiles/.config/opencode/opencode.json` (models, providers, warming)
- `dotfiles/.config/opencode/cli.json` (UI theme/animation)
- `dotfiles/.config/opencode/agents/github-workflow.md` (GitHub workflow agent)
- `dotfiles/.claude/settings.json` (session overrides like fullscreen dark theme)

### Workflow Skills

One set of skills in `dotfiles/.claude/skills/` covers the development workflow. Claude Code and opencode both read `~/.claude/skills`. `git-*` skills work on the local repo; `gh-*` skills work on GitHub. Run one as `/git-commit` in Claude Code or `@git-commit` in opencode.

| Skill | Purpose | Asks first |
|---|---|---|
| `git-status` | Show branch, PR and check state, and suggest the next step | – |
| `git-branch` | Create a `<type>/<description>` branch from the updated default branch | no |
| `git-commit` | Create a Conventional Commit, optionally closing an issue | no |
| `git-sync` | Update the default branch and clean up merged local branches | before deleting |
| `git-tag` | Create the next `major`, `minor` or `patch` version tag | before pushing |
| `gh-issue-open` | Open a structured issue | no |
| `gh-pr-open` | Push the branch and open a PR | no |
| `gh-pr-update` | Push new commits and refresh the PR title and description | no |
| `gh-pr-merge` | Check, merge and clean up an open PR (squash by default) | yes |
| `gh-pr-close` | Close a PR without merging | yes |

`gh-pr-merge`, `gh-pr-close` and `git-tag` only run when you invoke them yourself.

### Go Debugging

Run the `go-debug` skill in a Go project to set up debugging in Neovim (nvim-dap with Delve). It finds the project's programs and writes a `.vscode/launch.json` entry for each. Then open a Go file, set a breakpoint with `<F9>` and start with `<F5>`.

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
