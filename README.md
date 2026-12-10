# dotfiles

One command sets up a new Mac or Windows machine for development, including Claude Code with my full agent setup.

## Install

**Windows** (PowerShell):

```powershell
git clone https://github.com/aaronauld/dotfiles.git $HOME\dotfiles; powershell -ExecutionPolicy Bypass -File $HOME\dotfiles\install.ps1
```

**Mac:**

```bash
git clone https://github.com/aaronauld/dotfiles.git ~/dotfiles && bash ~/dotfiles/install.sh
```

The scripts are safe to re-run. To update later: `git pull`, then run the installer again.

## What it does

| Step | Details |
|---|---|
| Tools | git, GitHub CLI, Node LTS, pnpm, uv, ripgrep, fd, jq, fzf (winget on Windows, Homebrew on Mac) |
| Git | Adds `git/.gitconfig` as an `include`, so your existing identity and settings are kept. Asks for name and email only if they aren't set |
| GitHub | `gh auth login` (browser) and `gh auth setup-git`, so private repos clone over HTTPS without SSH keys |
| Shell (Mac) | Copies `shell/.zshrc` |
| VS Code | Installs the extensions in `vscode/extensions.txt` and copies `vscode/settings.json` |
| Font | FiraCode Nerd Font (Homebrew on Mac, Scoop on Windows if present) |
| Claude Code | Installs or updates Claude Code, clones the private [claude-config](https://github.com/aaronauld/claude-config) to `~/projects/claude-config`, and runs its installer (global instructions, status line, and the pstack, ponytail and afk plugins) |

## Git defaults

`git/.gitconfig` sets: Git LFS, `autocrlf = input`, `init.defaultBranch = main`, `pull.rebase = false`, `push.autoSetupRemote`, `fetch.prune` and `rerere`.
