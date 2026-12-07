-- ============================================================================
-- lua/config/autocmds.lua — External edit sync & live Yarch theme reload
-- ============================================================================

local augroup = vim.api.nvim_create_augroup
local autocmd = vim.api.nvim_create_autocmd

-- Auto-reload buffers when modified by claude, agy, or git
autocmd({ "FocusGained", "BufEnter", "CursorHold", "CursorHoldI", "TermClose", "TermLeave" }, {
  group = augroup("yarch_autoread", { clear = true }),
  callback = function()
    if vim.fn.mode() ~= "c" and vim.bo.buftype == "" then
      vim.cmd("silent! checktime")
    end
  end,
})

autocmd("FileChangedShellPost", {
  group = augroup("yarch_autoread_notify", { clear = true }),
  callback = function()
    vim.notify("File reloaded (updated externally)", vim.log.levels.INFO)
  end,
})

-- Live-reload Yarch colorscheme when yarch-dotfiles-theme sends SIGUSR1
autocmd("Signal", {
  group = augroup("yarch_theme_reload", { clear = true }),
  pattern = "SIGUSR1",
  callback = function()
    vim.schedule(function()
      pcall(vim.cmd.colorscheme, "yarch")
    end)
  end,
})

-- Highlight yanked text briefly
autocmd("TextYankPost", {
  group = augroup("yarch_yank_hl", { clear = true }),
  callback = function()
    vim.highlight.on_yank({ timeout = 180 })
  end,
})

-- Equalize splits when terminal resizes
autocmd("VimResized", {
  group = augroup("yarch_resize_splits", { clear = true }),
  callback = function()
    local current_tab = vim.fn.tabpagenr()
    vim.cmd("tabdo wincmd =")
    vim.cmd("tabnext " .. current_tab)
  end,
})

-- Close utility buffers with q
autocmd("FileType", {
  group = augroup("yarch_close_with_q", { clear = true }),
  pattern = { "help", "qf", "man", "lspinfo", "checkhealth", "notify" },
  callback = function(event)
    vim.bo[event.buf].buflisted = false
    vim.keymap.set("n", "q", "<cmd>close<CR>", { buffer = event.buf, silent = true })
  end,
})
