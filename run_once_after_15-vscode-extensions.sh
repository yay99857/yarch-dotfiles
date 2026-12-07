#!/usr/bin/env bash
# Chezmoi hook: install curated dev extensions when VS Code is present.
# Idempotent: skips already-installed extensions and never fails offline installs.

set -euo pipefail

if ! command -v code >/dev/null 2>&1; then
  exit 0
fi

EXTENSIONS=(
  "vscjava.vscode-java-pack"
  "vscjava.vscode-gradle"
  "rust-lang.rust-analyzer"
  "ms-python.python"
  "sumneko.lua"
  "tamasfe.even-better-toml"
  "editorconfig.editorconfig"
  "anthropic.claude-code"
)

INSTALLED="$(code --list-extensions 2>/dev/null || true)"

for ext in "${EXTENSIONS[@]}"; do
  if printf '%s\n' "$INSTALLED" | grep -Fxiq "$ext"; then
    continue
  fi
  echo "yarch-dotfiles: installing VS Code extension $ext..."
  code --install-extension "$ext" --force >/dev/null 2>&1 || echo "yarch-dotfiles: skipped $ext (unavailable or offline)"
done
