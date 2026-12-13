#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OS="$(uname -s)"
XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"

link_file() {
  local src="$1"
  local dst="$2"

  mkdir -p "$(dirname "$dst")"

  if [[ -L "$dst" ]] && [[ "$(readlink "$dst")" == "$src" ]]; then
    echo "  [ok] $dst -> $src"
    return
  fi

  if [[ -e "$dst" || -L "$dst" ]]; then
    if [[ -L "$dst" && ! -e "$dst" ]]; then
      rm -f "$dst"
    elif [[ -f "$dst" && ! -L "$dst" ]] && cmp -s "$src" "$dst"; then
      rm -f "$dst"
    else
      local backup="${dst}.bak.$(date +%Y%m%d%H%M%S)"
      mv "$dst" "$backup"
      echo "  [backup] $dst -> $backup"
    fi
  fi

  ln -s "$src" "$dst"
  echo "  [link] $dst -> $src"
}

echo "==> Installing dotfiles from $DOTFILES_DIR (OS: $OS)"

# Cross-platform configs (macOS + Linux)
link_file "$DOTFILES_DIR/shell/zshrc" "$HOME/.zshrc"
link_file "$DOTFILES_DIR/git/config" "$XDG_CONFIG_HOME/git/config"
link_file "$DOTFILES_DIR/git/ignore" "$XDG_CONFIG_HOME/git/ignore"

# Cross-agent global rules (Antigravity, Codex, Claude Code)
link_file "$DOTFILES_DIR/agents/AGENTS.md" "$HOME/.gemini/config/GEMINI.md"
link_file "$DOTFILES_DIR/agents/AGENTS.md" "$HOME/.codex/AGENTS.md"
link_file "$DOTFILES_DIR/agents/AGENTS.md" "$HOME/.claude/CLAUDE.md"

# macOS-only configs
if [[ "$OS" == "Darwin" ]]; then
  link_file "$DOTFILES_DIR/shell/zprofile.macos" "$HOME/.zprofile"
  link_file "$DOTFILES_DIR/ghostty/config" "$XDG_CONFIG_HOME/ghostty/config"
  link_file "$DOTFILES_DIR/ghostty/themes/maple-dark" "$XDG_CONFIG_HOME/ghostty/themes/maple-dark"
fi

echo "==> Done! Open a new shell (or run: exec zsh -l) to reload."
