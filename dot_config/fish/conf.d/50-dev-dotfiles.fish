# ============================================================================
# 50-dev-dotfiles.fish — Terminal AI Dev Environment (Yarch-themed)
# Managed by Chezmoi (yarch-dotfiles); keeps ~/.config/fish/config.fish clean.
# ============================================================================

# --- Personal Regional Preferences ------------------------------------------
set -gx TZ America/Sao_Paulo
set -gx WEATHER_CITY Curitiba

# --- Auto-detect JDK 21+ from Gradle toolchains if `java` is not in PATH ----
if not command -q java; and test -d ~/.gradle/jdks
    for jdk in ~/.gradle/jdks/*21* ~/.gradle/jdks/*25* ~/.gradle/jdks/*17*
        if test -x "$jdk/bin/java"
            set -gx JAVA_HOME "$jdk"
            fish_add_path -g "$jdk/bin"
            break
        end
    end
end

# --- Ripgrep ----------------------------------------------------------------
if test -f ~/.config/ripgrep/ripgreprc
    set -gx RIPGREP_CONFIG_PATH ~/.config/ripgrep/ripgreprc
end

# --- Lazygit (user config + live Yarch theme overlay) -----------------------
if test -f ~/.config/lazygit/config.yml
    if test -f ~/.local/state/yarch/lazygit/theme.yml
        set -gx LG_CONFIG_FILE "$HOME/.config/lazygit/config.yml,$HOME/.local/state/yarch/lazygit/theme.yml"
    else
        set -gx LG_CONFIG_FILE "$HOME/.config/lazygit/config.yml"
    end
end

# --- fzf + fd + rg + bat (with dynamic Yarch theme colors) ------------------
if command -q fd
    set -gx FZF_DEFAULT_COMMAND 'fd --type f --hidden --follow --exclude .git'
    set -gx FZF_CTRL_T_COMMAND "$FZF_DEFAULT_COMMAND"
    set -gx FZF_ALT_C_COMMAND 'fd --type d --hidden --follow --exclude .git'
end

function _yarch_load_fzf_opts --description 'Refresh FZF_DEFAULT_OPTS from active Yarch theme'
    set -l fzf_theme ~/.local/state/yarch/fzf/colors.fish
    if test -f $fzf_theme
        source $fzf_theme
    end

    set -l opts "--height=65% --layout=reverse --border=rounded --margin=1 --padding=0,1 --info=inline-right --prompt='▸ ' --pointer='▸' --marker='●'"
    if set -q YARCH_FZF_COLORS
        set opts "$opts --color=$YARCH_FZF_COLORS"
    end
    set -gx FZF_DEFAULT_OPTS $opts

    if command -q bat
        set -gx FZF_CTRL_T_OPTS "--preview 'bat --style=numbers --color=always --line-range=:200 {}'"
    end
    if command -q eza
        set -gx FZF_ALT_C_OPTS "--preview 'eza --tree --level=2 --color=always {} | head -n 120'"
    end
end

_yarch_load_fzf_opts

# --- Interactive Aliases & Workflow Functions -------------------------------
if status is-interactive
    # Herdr CLI shorthand (matches `herdr-core --help`)
    if command -q herdr-core
        alias hc herdr-core
    end

    # Tmux dev session, project switcher, worktree & dotfiles shortcuts
    command -q dev-tmux; and alias dev dev-tmux
    command -q dev-pick; and alias dp dev-pick
    command -q dev-wt;   and alias wt dev-wt
    command -q chezmoi;  and alias dots chezmoi

    # Ensure lazygit always uses layered config + Yarch theme
    function lg --wraps lazygit --description 'Launch lazygit with Yarch theme'
        set -lx LG_CONFIG_FILE "$HOME/.config/lazygit/config.yml,$HOME/.local/state/yarch/lazygit/theme.yml"
        command lazygit $argv
    end

    # Switch Yarch theme and refresh FZF colors in current shell immediately
    function ytheme --wraps 'yarch theme' --description 'Run yarch theme and reload shell fzf palette'
        yarch theme $argv
        _yarch_load_fzf_opts
    end

    # Interactive ripgrep + fzf + bat -> open exact line in Neovim
    function rgf --description 'Live grep with rg + fzf + bat and open match in nvim'
        set -l initial_query (string join ' ' $argv)
        set -l match (
            rg --color=always --line-number --no-heading --smart-case "$initial_query" 2>/dev/null \
            | fzf --ansi \
                --delimiter ':' \
                --preview 'bat --style=numbers --color=always --highlight-line {2} {1}' \
                --preview-window 'up,60%,border-bottom,+{2}+3/3,~3'
        )
        if test -n "$match"
            set -l parts (string split ':' $match)
            nvim "+$parts[2]" "$parts[1]"
        end
    end

    # Clean cross-review of current git diff (defaults to claude; pass `agy` for Antigravity)
    function ai-review --description 'Clean git diff review using claude or agy'
        set -l tool claude
        if test (count $argv) -ge 1
            set tool $argv[1]
        end
        set -l prompt 'Faça um code review enxuto e objetivo do git diff atual (staged e unstaged). Foque em bugs, edge cases, concorrência e regressões.'
        switch $tool
            case claude
                claude "$prompt"
            case agy
                agy "$prompt"
            case '*'
                echo "Usage: ai-review [claude|agy]" >&2
                return 1
        end
    end
end
