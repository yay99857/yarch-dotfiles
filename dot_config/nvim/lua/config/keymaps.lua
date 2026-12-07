-- ============================================================================
-- lua/config/keymaps.lua — Core & AI-Workflow Keybindings
-- ============================================================================

local map = vim.keymap.set

-- Clear search highlight on Esc
map("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })

-- Save / Quit
map("n", "<leader>w", "<cmd>w<CR>", { desc = "Save buffer" })
map("n", "<leader>q", "<cmd>q<CR>", { desc = "Quit window" })
map("n", "<leader>Q", "<cmd>qa<CR>", { desc = "Quit all" })

-- Window navigation
map("n", "<C-h>", "<C-w>h", { desc = "Move to left window" })
map("n", "<C-j>", "<C-w>j", { desc = "Move to lower window" })
map("n", "<C-k>", "<C-w>k", { desc = "Move to upper window" })
map("n", "<C-l>", "<C-w>l", { desc = "Move to right window" })

-- Window splits & resizing
map("n", "<leader>|", "<cmd>vsplit<CR>", { desc = "Vertical split" })
map("n", "<leader>-", "<cmd>split<CR>", { desc = "Horizontal split" })
map("n", "<C-Up>", "<cmd>resize +2<CR>", { desc = "Increase height" })
map("n", "<C-Down>", "<cmd>resize -2<CR>", { desc = "Decrease height" })
map("n", "<C-Left>", "<cmd>vertical resize -4<CR>", { desc = "Decrease width" })
map("n", "<C-Right>", "<cmd>vertical resize +4<CR>", { desc = "Increase width" })

-- Buffers
map("n", "<S-h>", "<cmd>bprevious<CR>", { desc = "Previous buffer" })
map("n", "<S-l>", "<cmd>bnext<CR>", { desc = "Next buffer" })

-- Keep selection when indenting
map("v", "<", "<gv", { desc = "Indent left" })
map("v", ">", ">gv", { desc = "Indent right" })

-- Move selected lines cleanly
map("v", "J", ":m '>+1<CR>gv=gv", { desc = "Move selection down" })
map("v", "K", ":m '<-2<CR>gv=gv", { desc = "Move selection up" })

-- Center screen on jumps
map("n", "<C-d>", "<C-d>zz")
map("n", "<C-u>", "<C-u>zz")
map("n", "n", "nzzzv")
map("n", "N", "Nzzzv")

-- Diagnostics
map("n", "[d", function() vim.diagnostic.jump({ count = -1, float = true }) end, { desc = "Prev diagnostic" })
map("n", "]d", function() vim.diagnostic.jump({ count = 1, float = true }) end, { desc = "Next diagnostic" })
map("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Line diagnostics" })

-- ── AI Workflow Helpers (<leader>a...) ──────────────────────────────────────
-- Copy relative path + line range (ideal to paste into claude / agy without wasting tokens)
local function copy_to_clip(text, label)
  vim.fn.setreg("+", text)
  vim.notify((label or "Copied") .. ": " .. text, vim.log.levels.INFO)
end

map("n", "<leader>ay", function()
  local path = vim.fn.expand("%:.")
  local line = vim.fn.line(".")
  copy_to_clip(string.format("%s:%d", path, line), "AI ref")
end, { desc = "Copy path:line for AI" })

map("v", "<leader>ay", function()
  local path = vim.fn.expand("%:.")
  local start_line = vim.fn.line("v")
  local end_line = vim.fn.line(".")
  if start_line > end_line then
    start_line, end_line = end_line, start_line
  end
  copy_to_clip(string.format("%s:%d-%d", path, start_line, end_line), "AI ref")
end, { desc = "Copy path:L1-L2 for AI" })

map("n", "<leader>aY", function()
  local path = vim.fn.expand("%:.")
  copy_to_clip("@" .. path, "AI @mention")
end, { desc = "Copy @path mention for AI" })

map("n", "<leader>ar", function()
  vim.cmd("checktime")
  pcall(vim.cmd.colorscheme, "yarch")
  vim.notify("Buffers checked & Yarch theme refreshed", vim.log.levels.INFO)
end, { desc = "Reload files & Yarch theme" })

-- Open lazygit (tmux popup when inside tmux, otherwise floating terminal)
map("n", "<leader>gg", function()
  local lg_cfg = vim.fn.expand("~/.config/lazygit/config.yml")
    .. ","
    .. vim.fn.expand("~/.local/state/yarch/lazygit/theme.yml")
  if vim.env.TMUX then
    vim.fn.system({
      "tmux", "display-popup", "-E", "-w", "92%", "-h", "90%",
      "-d", vim.fn.getcwd(),
      string.format("LG_CONFIG_FILE='%s' lazygit", lg_cfg),
    })
  else
    local buf = vim.api.nvim_create_buf(false, true)
    local width = math.floor(vim.o.columns * 0.9)
    local height = math.floor(vim.o.lines * 0.88)
    local win = vim.api.nvim_open_win(buf, true, {
      relative = "editor",
      width = width,
      height = height,
      col = math.floor((vim.o.columns - width) / 2),
      row = math.floor((vim.o.lines - height) / 2),
      style = "minimal",
      border = "rounded",
      title = " lazygit ",
      title_pos = "center",
    })
    vim.fn.jobstart({ "lazygit" }, {
      term = true,
      env = { LG_CONFIG_FILE = lg_cfg },
      on_exit = function()
        if vim.api.nvim_win_is_valid(win) then
          vim.api.nvim_win_close(win, true)
        end
        vim.cmd("checktime")
      end,
    })
    vim.cmd("startinsert")
  end
end, { desc = "Lazygit" })
