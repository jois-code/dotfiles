-- lua/plugins/lsp.lua
return {
  -- ── Mason ────────────────────────────────────────────────────────────────
  {
    "williamboman/mason.nvim",
    cmd = "Mason",
    build = ":MasonUpdate",
    opts = {
      ui = {
        border = "rounded",
        icons = { package_installed = "✓", package_pending = "➜", package_uninstalled = "✗" },
      },
    },
  },

  -- ── Mason + LSP servers ──────────────────────────────────────────────────
  {
    "williamboman/mason-lspconfig.nvim",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      "williamboman/mason.nvim",
      "neovim/nvim-lspconfig",
    },
    config = function()
      require("mason-lspconfig").setup({
        ensure_installed = {
          "lua_ls",
          "pyright",
          "ts_ls",
          "html",
          "cssls",
          "jsonls",
          "tailwindcss",
          "emmet_language_server",
          "clangd",
          "rust_analyzer",
          "astro",
        },
        -- Servers are enabled explicitly below, after their settings exist.
        automatic_enable = false,
      })

      -- Install formatters/linters only when something is missing. This avoids
      -- a network call on every launch.
      local tools = {
        "clang-format",
        "stylua",
        "ruff",
        "prettier",
        "eslint_d",
      }

      local registry = require("mason-registry")
      local missing = {}
      for _, name in ipairs(tools) do
        if not registry.is_installed(name) then
          table.insert(missing, name)
        end
      end

      if #missing == 0 then
        return
      end

      registry.refresh(function()
        for _, name in ipairs(missing) do
          local ok, pkg = pcall(registry.get_package, name)
          if ok and not pkg:is_installed() then
            pkg:install()
          end
        end
      end)
    end,
  },

  -- ── LSP client config ────────────────────────────────────────────────────
  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = { "saghen/blink.cmp" },
    config = function()
      local signs
      if vim.g.have_nerd_font then
        signs = { Error = " ", Warn = " ", Hint = "󰠠 ", Info = " " }
      else
        signs = { Error = "E", Warn = "W", Hint = "H", Info = "I" }
      end

      vim.diagnostic.config({
        virtual_text = { prefix = "●", source = "if_many" },
        signs = {
          text = {
            [vim.diagnostic.severity.ERROR] = signs.Error,
            [vim.diagnostic.severity.WARN] = signs.Warn,
            [vim.diagnostic.severity.HINT] = signs.Hint,
            [vim.diagnostic.severity.INFO] = signs.Info,
          },
        },
        underline = true,
        update_in_insert = false,
        severity_sort = true,
        float = { border = "rounded", source = "always" },
      })

      local capabilities = require("blink.cmp").get_lsp_capabilities()
      capabilities.textDocument.foldingRange = {
        dynamicRegistration = false,
        lineFoldingOnly = true,
      }
      vim.lsp.config("*", { capabilities = capabilities })

      local servers = {
        lua_ls = {
          settings = {
            Lua = {
              diagnostics = { globals = { "vim" } },
              workspace = { checkThirdParty = false },
              telemetry = { enable = false },
              completion = { callSnippet = "Replace" },
            },
          },
        },

        pyright = {
          settings = {
            python = {
              analysis = {
                typeCheckingMode = "basic",
                autoSearchPaths = true,
                useLibraryCodeForTypes = true,
              },
            },
          },
        },

        ts_ls = {
          settings = {
            typescript = { inlayHints = { includeInlayParameterNameHints = "all" } },
            javascript = { inlayHints = { includeInlayParameterNameHints = "all" } },
          },
        },

        clangd = {
          cmd = {
            "clangd",
            "--background-index",
            "--clang-tidy",
            "--header-insertion=iwyu",
            "--completion-style=detailed",
            "--function-arg-placeholders",
            "--fallback-style=llvm",
          },
          init_options = {
            usePlaceholders = true,
            completeUnimported = true,
            clangdFileStatus = true,
          },
        },

        html = {},
        cssls = {},
        jsonls = {},
        tailwindcss = {},
        emmet_language_server = {},
        rust_analyzer = {},
        astro = {},
      }

      local server_names = vim.tbl_keys(servers)
      vim.g.lsp_servers = server_names
      for name, cfg in pairs(servers) do
        vim.lsp.config(name, cfg)
      end
      if vim.g.intellisense_enabled ~= false then
        vim.lsp.enable(server_names)
      end
    end,
  },

  -- ── Formatting ───────────────────────────────────────────────────────────
  {
    "stevearc/conform.nvim",
    cmd = "ConformInfo",
    keys = {
      {
        "<leader>cf",
        function()
          require("conform").format({ async = true, lsp_format = "fallback" })
        end,
        desc = "Format buffer",
      },
    },
    opts = {
      default_format_opts = { timeout_ms = 5000 },
      formatters_by_ft = {
        lua = { "stylua" },
        python = { "ruff_organize_imports", "ruff_format" },
        javascript = { "prettier" },
        javascriptreact = { "prettier" },
        typescript = { "prettier" },
        typescriptreact = { "prettier" },
        html = { "prettier" },
        css = { "prettier" },
        json = { "prettier" },
        yaml = { "prettier" },
        markdown = { "prettier" },
        c = { "clang-format" },
        cpp = { "clang-format" },
        rust = { "rustfmt" },
        astro = { "prettier" },
      },
    },
  },

  -- ── Linting ──────────────────────────────────────────────────────────────
  {
    "mfussenegger/nvim-lint",
    event = { "BufReadPost", "BufNewFile" },
    config = function()
      local lint = require("lint")

      lint.linters_by_ft = {
        python = { "ruff" },
        javascript = { "eslint_d" },
        javascriptreact = { "eslint_d" },
        typescript = { "eslint_d" },
        typescriptreact = { "eslint_d" },
      }

      vim.api.nvim_create_autocmd("BufWritePost", {
        group = vim.api.nvim_create_augroup("UserLint", { clear = true }),
        callback = function()
          if vim.g.intellisense_enabled == false then
            return
          end
          lint.try_lint()
        end,
      })
    end,
  },

  -- ── Completion ───────────────────────────────────────────────────────────
  {
    "saghen/blink.cmp",
    event = { "InsertEnter", "CmdlineEnter" },
    version = "*",
    dependencies = { "rafamadriz/friendly-snippets" },
    opts = {
      keymap = {
        preset = "default",
        ["<CR>"] = { "accept", "fallback" },
        ["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
        ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
        ["<C-e>"] = { "cancel", "fallback" },
        ["<C-b>"] = { "scroll_documentation_up", "fallback" },
        ["<C-f>"] = { "scroll_documentation_down", "fallback" },
        ["<C-Space>"] = { "show", "show_documentation", "hide_documentation" },
      },
      appearance = {
        nerd_font_variant = "mono",
      },
      completion = {
        documentation = {
          auto_show = true,
          auto_show_delay_ms = 200,
          window = { border = "rounded" },
        },
        menu = { border = "rounded" },
        ghost_text = { enabled = true },
      },
      signature = { enabled = true, window = { border = "rounded" } },
      sources = { default = { "lsp", "path", "snippets", "buffer" } },
    },
    config = function(_, opts)
      opts.enabled = function()
        return vim.g.intellisense_enabled ~= false and vim.b.completion ~= false
      end
      require("blink.cmp").setup(opts)
    end,
  },
}
