#!/usr/bin/env bash
# aaronauld/dotfiles: macOS setup. Safe to re-run.
# Usage: bash install.sh
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
step() { printf '\n\033[36m> %s\033[0m\n' "$1"; }

step "Homebrew"
if ! command -v brew >/dev/null; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> "$HOME/.zprofile"
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

step "Tools"
brew install git git-lfs gh node pnpm uv ripgrep fd jq fzf
brew install --cask font-fira-code-nerd-font || true

step "Git"
git lfs install >/dev/null
INCLUDE="$DOTFILES/git/.gitconfig"
git config --global --get-all include.path | grep -qxF "$INCLUDE" || git config --global --add include.path "$INCLUDE"
[ -n "$(git config --global user.name || true)" ]  || { read -rp "  Git name: " v;  git config --global user.name "$v"; }
[ -n "$(git config --global user.email || true)" ] || { read -rp "  Git email: " v; git config --global user.email "$v"; }

step "Shell"
cp "$DOTFILES/shell/.zshrc" "$HOME/.zshrc"

step "GitHub login"
gh auth status >/dev/null 2>&1 || gh auth login --web --git-protocol https
gh auth setup-git

step "VS Code"
if command -v code >/dev/null; then
  grep -v '^#' "$DOTFILES/vscode/extensions.txt" | grep -v '^$' | xargs -I{} code --install-extension {} --force >/dev/null
  VS="$HOME/Library/Application Support/Code/User/settings.json"
  [ -f "$VS" ] && cp "$VS" "$VS.bak"
  cp "$DOTFILES/vscode/settings.json" "$VS"
else
  echo "  'code' not on PATH, skipped. Install VS Code and re-run."
fi

step "Claude Code"
command -v claude >/dev/null || { curl -fsSL https://claude.ai/install.sh | bash; export PATH="$HOME/.local/bin:$PATH"; }
claude update >/dev/null || true
CONFIG="$HOME/projects/claude-config"
if [ -d "$CONFIG/.git" ]; then git -C "$CONFIG" pull --quiet; else gh repo clone aaronauld/claude-config "$CONFIG"; fi
node "$CONFIG/install.mjs"

printf '\n\033[32mDone. Restart your terminal and Claude Code.\033[0m\n'
