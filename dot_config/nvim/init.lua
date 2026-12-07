-- ============================================================================
-- init.lua — Fast, Modular Neovim Config (Yarch + tmux + AI CLI Workflow)
-- Personal overrides go in: lua/config/local.lua (untracked)
-- ============================================================================

vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Set to true in lua/config/local.lua if you switch to a Nerd Font
vim.g.have_nerd_font = false

require("config.options")
require("config.keymaps")
require("config.autocmds")

-- Load dynamic Yarch theme immediately (works even before plugins install)
pcall(vim.cmd.colorscheme, "yarch")

-- Plugin manager (lazy.nvim)
require("config.lazy")

-- Optional user overrides (never tracked by git)
pcall(require, "config.local")
