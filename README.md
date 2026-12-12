# yarch-dotfiles

Personal dotfiles in **Chezmoi** format built natively for **Yarch** (`yarch dotfiles <url>` and the Yarch installer).

Includes a full development environment synced **live** with all 18 **Yarch themes** (dark & light):
**`VS Code`** · **`tmux`** · **`Neovim` (+ `nvim-jdtls` / LSP)** · **`Claude Code`** · **`Antigravity (agy)`** · **`Herdr`** · **`lazygit`** · **`git-delta`** · **`ripgrep`** · **`fzf`** · **`Fish`**.

---

## Install (Yarch Installer or Existing Machine)

During the **Yarch Installer**, when prompted for a dotfiles repository URL, enter:

```text
https://github.com/senna1147/yarch-dotfiles
```

Or apply on any existing Yarch machine:

```bash
yarch dotfiles https://github.com/senna1147/yarch-dotfiles
```

To pull updates later:

```bash
chezmoi update
yarch apply
```

---

## Personal Preferences Included

| Preference | Value | Where configured |
| :--- | :--- | :--- |
| **Timezone** | `America/Sao_Paulo` | `environment.d/90-personal.conf`, Fish, `run_once_after_10-system-prefs.sh` |
| **Weather** | `Curitiba` | `WEATHER_CITY=Curitiba` (Waybar Yarch `weather` plugin) |
| **Keyboard** | `br-abnt2` | `run_once_after_10-system-prefs.sh` (`yarch keyboard set br-abnt2`) |
| **Yarch Plugins** | `weather`, `clipboard` | `~/.config/yarch/plugins.txt` |

---

## Live Yarch Theme Sync

Every time you switch themes (`SUPER+T`, `yarch theme set <name>`, or `ytheme set <name>`), the hook `~/.config/yarch/hooks/post-apply.d/10-dotfiles-theme` reads `~/.local/state/yarch/theme.json` and updates:

| Tool | Target | Live Reload |
| :--- | :--- | :--- |
| **tmux** | `~/.local/state/yarch/tmux/theme.conf` | Yes (`tmux source-file`) |
| **Neovim** | `colors/yarch.lua` (reads `theme.json`) | Yes (`SIGUSR1`) |
| **Herdr** | `~/.config/herdr-app/themes/yarch.json` | Yes (Herdr live theme) |
| **VS Code** | `~/.vscode/extensions/yarch.yarch-theme-1.0.0/` (all 18 `Yarch: <name>` themes) | Yes (instant live switch via `settings.json`, no Reload Window) |
| **lazygit** | `~/.local/state/yarch/lazygit/theme.yml` | On launch via `LG_CONFIG_FILE` |
| **git-delta** | `~/.local/state/yarch/delta/theme.gitconfig` | Automatic via `~/.gitconfig` include |
| **fzf** | `~/.local/state/yarch/fzf/colors.{fish,sh}` | Next shell or `ytheme` |

---

## Key Workflows & Shortcuts

### Fish CLI Commands
| Command | Action |
| :--- | :--- |
| `dev [dir] [claude\|agy\|shell]` | Open/attach standardized `tmux` workspace (`code` + `ops`) |
| `dp` | Fuzzy project & tmux session switcher (`Enter`: Claude · `Ctrl+A`: Agy) |
| `wt <branch> [claude\|agy\|none]` | Create isolated `git worktree` for parallel AI work |
| `ai-init` | Scaffold `AGENTS.md`, `CLAUDE.md` (`@AGENTS.md`) and `docs/` |
| `ai-review [claude\|agy]` | Fresh cross-review of current `git diff` |
| `rgf [query]` | Live `rg` + `fzf` + `bat` search → open exact line in Neovim |
| `lg` | Launch `lazygit` with Yarch theme & `/usr/bin/delta` |
| `hc` | Shorthand for `herdr-core` |
| `ytheme set <name>` | Switch Yarch theme + refresh `fzf` in current shell |
| `dots` | Shorthand for `chezmoi` (`dots diff`, `dots apply`, `dots edit`) |

### `tmux` (Prefix: `Ctrl+a`)
- `Alt + h/j/k/l`: pane focus (no prefix) · `Alt + 1..9`: jump to window
- `Prefix + |` / `-`: vertical / horizontal split (preserves cwd)
- `Prefix + g`: `lazygit` popup · `Prefix + f`: `dev-pick` popup · `Prefix + t`: shell popup
- `Prefix + C` / `A`: quick `claude` / `agy` popup · `Prefix + z`: zoom · `Prefix + r`: reload

### `Neovim` (Leader: `Space`)
- `<Space>ff` / `<Space><Space>`: find files (`fd` + `fzf-lua`) · `<Space>fg`: live grep (`rg`)
- `-` / `<Space>e`: file explorer (`oil.nvim`) · `<Space>gg`: `lazygit`
- `<Space>ay`: copy `relative/path:L1-L2` for AI prompts · `<Space>aY`: copy `@relative/path`
- `gd` / `gr` / `K` / `<Space>rn`: LSP nav & zero-token rename · `:Mason`: manage LSPs
- **Java (`nvim-jdtls`):** auto-detects JDK 21+ & runtimes (including `~/.gradle/jdks`), isolated workspace per project, `<Space>co` organize imports, `<Space>cv`/`cc`/`cm` extract variable/constant/method.

### Local Machine Overrides (Untracked)
- **tmux:** `~/.config/tmux/tmux.local.conf`
- **Neovim:** `~/.config/nvim/lua/config/local.lua` (e.g. `vim.g.have_nerd_font = true`)
