-- ============================================================================
-- lua/plugins/code.lua — LSP (Java/jdtls, Lua, Python, Rust, TS), Treesitter, Conform
-- ============================================================================

return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "master",
    build = ":TSUpdate",
    event = { "BufReadPost", "BufNewFile" },
    config = function()
      local ok, ts = pcall(require, "nvim-treesitter.configs")
      if not ok then
        return
      end
      ts.setup({
        ensure_installed = {
          "bash", "fish", "java", "javascript", "json", "lua",
          "markdown", "markdown_inline", "python", "rust", "toml",
          "typescript", "vim", "vimdoc", "yaml",
        },
        auto_install = false,
        highlight = { enable = true },
        indent = { enable = true },
      })
    end,
  },

  -- Dedicated Eclipse JDTLS integration (loaded only for Java files via ftplugin/java.lua)
  {
    "mfussenegger/nvim-jdtls",
    ft = "java",
  },

  {
    "williamboman/mason.nvim",
    cmd = "Mason",
    opts = {
      ui = {
        border = "rounded",
        icons = {
          package_installed = "●",
          package_pending = "◌",
          package_uninstalled = "○",
        },
      },
    },
  },

  {
    "williamboman/mason-lspconfig.nvim",
    dependencies = {
      "williamboman/mason.nvim",
      "neovim/nvim-lspconfig",
    },
    event = { "BufReadPre", "BufNewFile" },
    config = function()
      -- LSP keymaps attached only when a real language server connects
      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("yarch_lsp_attach", { clear = true }),
        callback = function(event)
          local map = function(lhs, rhs, desc)
            vim.keymap.set("n", lhs, rhs, { buffer = event.buf, desc = desc })
          end
          map("gd", vim.lsp.buf.definition, "Go to definition")
          map("gD", vim.lsp.buf.declaration, "Go to declaration")
          map("gI", vim.lsp.buf.implementation, "Go to implementation")
          map("gr", vim.lsp.buf.references, "References")
          map("K", vim.lsp.buf.hover, "Hover docs")
          map("<leader>rn", vim.lsp.buf.rename, "LSP Rename (0 tokens)")
          map("<leader>ca", vim.lsp.buf.code_action, "Code action")
        end,
      })

      -- Exclude jdtls from mason-lspconfig auto-enable so nvim-jdtls owns Java cleanly
      require("mason-lspconfig").setup({
        ensure_installed = {},
        automatic_enable = {
          exclude = { "jdtls" },
        },
      })

      -- Enable system-installed rust-analyzer automatically when available
      if vim.fn.executable("rust-analyzer") == 1 then
        pcall(vim.lsp.enable, "rust_analyzer")
      end
    end,
  },

  {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = { "ConformInfo" },
    keys = {
      {
        "<leader>cf",
        function()
          require("conform").format({ async = true, lsp_format = "fallback" })
        end,
        mode = { "n", "v" },
        desc = "Format buffer",
      },
      {
        "<leader>uf",
        function()
          vim.g.autoformat = not vim.g.autoformat
          vim.notify("Autoformat on save: " .. (vim.g.autoformat and "ON" or "OFF"))
        end,
        desc = "Toggle format on save",
      },
    },
    init = function()
      vim.g.autoformat = false -- Opt-in so AI/external edits aren't silently reformatted
    end,
    opts = {
      format_on_save = function()
        if not vim.g.autoformat then
          return nil
        end
        return { timeout_ms = 500, lsp_format = "fallback" }
      end,
      formatters_by_ft = {
        lua = { "stylua" },
        python = { "ruff_format", "black" },
        javascript = { "prettier" },
        typescript = { "prettier" },
        json = { "prettier" },
        rust = { "rustfmt" },
      },
    },
  },
}
