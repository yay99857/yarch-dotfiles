-- ============================================================================
-- lua/plugins/ui.lua — Lightweight, crisp UI (mini.nvim + which-key)
-- ============================================================================

return {
  {
    "echasnovski/mini.nvim",
    version = false,
    config = function()
      local use_icons = vim.g.have_nerd_font == true

      -- Clean statusline that automatically uses our Yarch highlights
      require("mini.statusline").setup({
        use_icons = use_icons,
        set_vim_settings = false,
      })

      -- Essential editing ergonomics (zero bloat)
      require("mini.pairs").setup()
      require("mini.surround").setup()
      require("mini.comment").setup()
      require("mini.bufremove").setup()
      require("mini.completion").setup({
        delay = { completion = 120, info = 150, signature = 100 },
        window = {
          info = { border = "rounded" },
          signature = { border = "rounded" },
        },
      })

      vim.keymap.set("n", "<leader>bd", function()
        require("mini.bufremove").delete(0, false)
      end, { desc = "Delete buffer" })
    end,
  },

  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      preset = "helix",
      delay = 300,
      icons = {
        mappings = vim.g.have_nerd_font == true,
        separator = "→",
        group = "+ ",
      },
      spec = {
        { "<leader>a", group = "AI / Yarch" },
        { "<leader>b", group = "Buffer" },
        { "<leader>c", group = "Code / LSP" },
        { "<leader>f", group = "Find (fzf + rg)" },
        { "<leader>g", group = "Git" },
        { "<leader>h", group = "Hunks" },
        { "<leader>u", group = "Toggles" },
      },
    },
  },
}
