-- ============================================================================
-- lua/plugins/editor.lua — fzf-lua (rg + fd + fzf), oil.nvim, gitsigns
-- ============================================================================

return {
  {
    "ibhagwan/fzf-lua",
    keys = {
      { "<leader>ff", function() require("fzf-lua").files() end, desc = "Find files (fd)" },
      { "<leader>fg", function() require("fzf-lua").live_grep() end, desc = "Live grep (rg)" },
      { "<leader>fw", function() require("fzf-lua").grep_cword() end, desc = "Grep word under cursor" },
      { "<leader>fb", function() require("fzf-lua").buffers() end, desc = "Buffers" },
      { "<leader>fr", function() require("fzf-lua").oldfiles() end, desc = "Recent files" },
      { "<leader>fs", function() require("fzf-lua").lsp_document_symbols() end, desc = "Document symbols" },
      { "<leader>fd", function() require("fzf-lua").diagnostics_workspace() end, desc = "Workspace diagnostics" },
      { "<leader>fh", function() require("fzf-lua").help_tags() end, desc = "Help tags" },
      { "<leader>gs", function() require("fzf-lua").git_status() end, desc = "Git status" },
      { "<leader>gc", function() require("fzf-lua").git_commits() end, desc = "Git commits" },
      { "<leader><leader>", function() require("fzf-lua").files() end, desc = "Find files" },
    },
    opts = function()
      local use_icons = vim.g.have_nerd_font == true
      return {
        "border-fused",
        winopts = {
          height = 0.85,
          width = 0.88,
          border = "rounded",
          preview = {
            border = "rounded",
            layout = "flex",
            flip_columns = 120,
          },
        },
        defaults = {
          file_icons = use_icons,
          git_icons = use_icons,
          color_icons = use_icons,
        },
        files = {
          cmd = "fd --type f --hidden --follow --exclude .git",
        },
        grep = {
          rg_opts = "--column --line-number --no-heading --color=always --smart-case --max-columns=240 -e",
        },
      }
    end,
  },

  {
    "stevearc/oil.nvim",
    keys = {
      { "-", "<cmd>Oil<CR>", desc = "Open parent directory" },
      { "<leader>e", "<cmd>Oil<CR>", desc = "File explorer (Oil)" },
    },
    opts = function()
      return {
        default_file_explorer = true,
        columns = vim.g.have_nerd_font and { "icon" } or {},
        view_options = {
          show_hidden = true,
        },
        float = {
          padding = 2,
          border = "rounded",
        },
        keymaps = {
          ["q"] = "actions.close",
        },
      }
    end,
  },

  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = {
      signs = {
        add = { text = "▎" },
        change = { text = "▎" },
        delete = { text = "▁" },
        topdelete = { text = "▔" },
        changedelete = { text = "▎" },
        untracked = { text = "┆" },
      },
      on_attach = function(bufnr)
        local gs = require("gitsigns")
        local map = function(mode, lhs, rhs, desc)
          vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
        end
        map("n", "]h", function() gs.nav_hunk("next") end, "Next git hunk")
        map("n", "[h", function() gs.nav_hunk("prev") end, "Prev git hunk")
        map("n", "<leader>hp", gs.preview_hunk, "Preview hunk")
        map("n", "<leader>hs", gs.stage_hunk, "Stage hunk")
        map("n", "<leader>hr", gs.reset_hunk, "Reset hunk")
        map("n", "<leader>hb", function() gs.blame_line({ full = true }) end, "Blame line")
        map("n", "<leader>hd", gs.diffthis, "Diff this file")
      end,
    },
  },
}
