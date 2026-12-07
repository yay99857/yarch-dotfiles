#!/usr/bin/env bash
# Chezmoi hook: apply personal regional preferences and git delta includes safely.
# Never fails unattended installs if sudo isn't available without a password.

set -euo pipefail

# 1. Timezone: America/Sao_Paulo
if command -v timedatectl >/dev/null 2>&1; then
  current_tz="$(timedatectl show -p Timezone --value 2>/dev/null || true)"
  if [[ "$current_tz" != "America/Sao_Paulo" ]]; then
    if [[ "$(id -u)" -eq 0 ]]; then
      timedatectl set-timezone America/Sao_Paulo || true
    elif sudo -n true 2>/dev/null; then
      sudo timedatectl set-timezone America/Sao_Paulo || true
    else
      echo "yarch-dotfiles: run 'sudo timedatectl set-timezone America/Sao_Paulo' to set system timezone."
    fi
  fi
fi

# 2. Keyboard: br-abnt2 (via Yarch CLI when available)
current_km=""
if [[ -f /etc/vconsole.conf ]]; then
  current_km="$(grep -E '^KEYMAP=' /etc/vconsole.conf | head -n1 | cut -d= -f2 | tr -d '"' || true)"
fi
if [[ "$current_km" != "br-abnt2" ]] && command -v yarch >/dev/null 2>&1; then
  if [[ "$(id -u)" -eq 0 ]] || sudo -n true 2>/dev/null; then
    yarch keyboard set br-abnt2 || true
  else
    echo "yarch-dotfiles: run 'yarch keyboard set br-abnt2' to set system keyboard."
  fi
fi

# 3. Git includes (preserve existing ~/.gitconfig [user] and [credential])
if command -v git >/dev/null 2>&1; then
  # Clean legacy include if migrating from ~/dotfiles
  git config --global --unset-all include.path "$HOME/dotfiles/git/delta-base.gitconfig" 2>/dev/null || true

  for inc in \
    "$HOME/.config/git/delta-base.gitconfig" \
    "$HOME/.local/state/yarch/delta/theme.gitconfig"; do
    if ! git config --global --get-all include.path 2>/dev/null | grep -Fxq "$inc"; then
      git config --global --add include.path "$inc"
    fi
  done
fi
