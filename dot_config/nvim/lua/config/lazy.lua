-- ============================================================================
-- lua/config/lazy.lua — Bootstrap lazy.nvim
-- ============================================================================

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  local out = vim.fn.system({
    "git", "clone", "--filter=blob:none", "--branch=stable",
    "https://github.com/folke/lazy.nvim.git",
    lazypath,
  })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
    }, true, {})
    return
  end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  spec = { { import = "plugins" } },
  defaults = { lazy = false },
  install = { colorscheme = { "yarch" } },
  checker = { enabled = false },
  change_detection = { notify = false },
  ui = {
    border = "rounded",
    icons = vim.g.have_nerd_font and {} or {
      cmd = "CMD",
      config = "CFG",
      event = "EVT",
      ft = "FT",
      init = "INIT",
      keys = "KEY",
      plugin = "PLG",
      runtime = "RT",
      require = "REQ",
      source = "SRC",
      start = "▶",
      task = "✓",
      lazy = "○",
    },
  },
})
