#!/usr/bin/env bash
# Chezmoi hook: sync the active Yarch theme to tmux, nvim, Herdr, lazygit, delta & fzf.
set -euo pipefail

SYNC="$HOME/.local/bin/yarch-dotfiles-theme"
if [[ -x "$SYNC" && -f "$HOME/.local/state/yarch/theme.json" ]]; then
  "$SYNC" --set-herdr-theme || true
fi
