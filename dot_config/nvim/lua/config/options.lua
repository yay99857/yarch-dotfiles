-- ============================================================================
-- lua/config/options.lua — Clean, fast editor defaults
-- ============================================================================

local opt = vim.opt

-- Sync smoothly with external edits by claude / agy / git
opt.autoread = true
opt.updatetime = 250
opt.timeoutlen = 350

-- Line numbers & UI
opt.number = true
opt.relativenumber = true
opt.cursorline = true
opt.signcolumn = "yes"
opt.termguicolors = true
opt.showmode = false
opt.laststatus = 3
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.wrap = false
opt.winborder = "rounded"
opt.fillchars = { eob = " ", fold = " ", diff = "╱" }
opt.list = true
opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

-- Indentation
opt.expandtab = true
opt.tabstop = 2
opt.shiftwidth = 2
opt.softtabstop = 2
opt.smartindent = true

-- Search
opt.ignorecase = true
opt.smartcase = true
opt.hlsearch = true
opt.incsearch = true
opt.inccommand = "split"

-- Splits
opt.splitright = true
opt.splitbelow = true

-- Files, undo & clipboard
opt.swapfile = false
opt.backup = false
opt.undofile = true
opt.confirm = true
opt.clipboard = "unnamedplus"
opt.mouse = "a"

-- Completion
opt.completeopt = { "menu", "menuone", "noselect" }
opt.pumheight = 12
