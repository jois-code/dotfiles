-- lua/plugins/editor.lua
local treesitter_parsers = {
  "lua",
  "vim",
  "vimdoc",
  "python",
  "c",
  "cpp",
  "rust",
  "javascript",
  "typescript",
  "tsx",
  "html",
  "css",
  "json",
  "markdown",
  "markdown_inline",
  "bash",
  "yaml",
  "toml",
  "astro",
}

-- nvim-treesitter's main branch needs the tree-sitter CLI (>= 0.26).
-- Install it through Mason when it is not already on PATH, then install the
-- parsers. This keeps the first launch working on a clean macOS/Linux box.
local function ensure_treesitter_tool(callback)
  if vim.fn.executable("tree-sitter") == 1 then
    callback()
    return
  end

  local ok, registry = pcall(require, "mason-registry")
  if not ok then
    local ok_lazy, lazy = pcall(require, "lazy")
    if ok_lazy then
      pcall(lazy.load, { plugins = { "mason.nvim" } })
      ok, registry = pcall(require, "mason-registry")
    end
  end
  if not ok then
    return
  end

  if registry.is_installed("tree-sitter-cli") then
    callback()
    return
  end

  registry.refresh(function()
    local ok_pkg, pkg = pcall(registry.get_package, "tree-sitter-cli")
    if not ok_pkg then
      vim.notify("Install tree-sitter-cli from :Mason to enable tree-sitter parsers", vim.log.levels.WARN)
      return
    end

    pkg:install({}, function(success)
      if success then
        vim.schedule(callback)
      else
        vim.notify("Failed to install tree-sitter-cli", vim.log.levels.ERROR)
      end
    end)
  end)
end

return {
  -- ── Tree-sitter ──────────────────────────────────────────────────────────
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    config = function()
      require("nvim-treesitter").setup()

      -- The main branch does not enable highlighting automatically.
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("UserTreesitter", { clear = true }),
        callback = function(ev)
          pcall(vim.treesitter.start, ev.buf)
        end,
      })

      vim.api.nvim_create_autocmd("User", {
        pattern = "VeryLazy",
        once = true,
        callback = function()
          local missing = {}
          for _, lang in ipairs(treesitter_parsers) do
            if #vim.api.nvim_get_runtime_file("parser/" .. lang .. ".*", false) == 0 then
              table.insert(missing, lang)
            end
          end
          if #missing == 0 then
            return
          end

          if vim.fn.executable("cc") == 0 and vim.fn.executable("gcc") == 0 and vim.fn.executable("clang") == 0 then
            vim.notify("A C compiler is required to build tree-sitter parsers", vim.log.levels.WARN)
            return
          end

          ensure_treesitter_tool(function()
            require("nvim-treesitter").install(missing)
          end)
        end,
      })
    end,
  },

  -- ── Tree-sitter text objects ─────────────────────────────────────────────
  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    branch = "main",
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    config = function()
      require("nvim-treesitter-textobjects").setup({
        select = { lookahead = true },
        move = { set_jumps = true },
      })

      local select = require("nvim-treesitter-textobjects.select")
      local move = require("nvim-treesitter-textobjects.move")

      local function select_textobject(query, desc)
        return function()
          select.select_textobject(query, "textobjects")
        end, { desc = desc }
      end

      local function goto_next(query, desc)
        return function()
          move.goto_next_start(query, "textobjects")
        end, { desc = desc }
      end

      local function goto_prev(query, desc)
        return function()
          move.goto_previous_start(query, "textobjects")
        end, { desc = desc }
      end

      vim.keymap.set({ "x", "o" }, "af", select_textobject("@function.outer", "Function outer"))
      vim.keymap.set({ "x", "o" }, "if", select_textobject("@function.inner", "Function inner"))
      vim.keymap.set({ "x", "o" }, "ac", select_textobject("@class.outer", "Class outer"))
      vim.keymap.set({ "x", "o" }, "ic", select_textobject("@class.inner", "Class inner"))
      vim.keymap.set({ "x", "o" }, "aa", select_textobject("@parameter.outer", "Parameter outer"))
      vim.keymap.set({ "x", "o" }, "ia", select_textobject("@parameter.inner", "Parameter inner"))

      vim.keymap.set({ "n", "x", "o" }, "]f", goto_next("@function.outer", "Next function"))
      vim.keymap.set({ "n", "x", "o" }, "[f", goto_prev("@function.outer", "Previous function"))
      vim.keymap.set({ "n", "x", "o" }, "]c", goto_next("@class.outer", "Next class"))
      vim.keymap.set({ "n", "x", "o" }, "[c", goto_prev("@class.outer", "Previous class"))
    end,
  },

  -- ── Telescope ────────────────────────────────────────────────────────────
  {
    "nvim-telescope/telescope.nvim",
    cmd = "Telescope",
    dependencies = {
      "nvim-lua/plenary.nvim",
      { "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
      "nvim-telescope/telescope-ui-select.nvim",
    },
    keys = {
      {
        "<leader>ff",
        function()
          require("telescope.builtin").find_files()
        end,
        desc = "Find files",
      },
      {
        "<leader>fg",
        function()
          if vim.fn.executable("rg") == 0 then
            vim.notify("ripgrep (rg) is required for live grep", vim.log.levels.WARN)
            return
          end
          require("telescope.builtin").live_grep()
        end,
        desc = "Live grep",
      },
      {
        "<leader>fb",
        function()
          require("telescope.builtin").buffers()
        end,
        desc = "Buffers",
      },
      {
        "<leader>fh",
        function()
          require("telescope.builtin").help_tags()
        end,
        desc = "Help tags",
      },
      {
        "<leader>fr",
        function()
          require("telescope.builtin").oldfiles()
        end,
        desc = "Recent files",
      },
      {
        "<leader>fc",
        function()
          if vim.fn.executable("rg") == 0 then
            vim.notify("ripgrep (rg) is required for grep string", vim.log.levels.WARN)
            return
          end
          require("telescope.builtin").grep_string()
        end,
        desc = "Grep word under cursor",
      },
      {
        "<leader>fs",
        function()
          require("telescope.builtin").lsp_document_symbols()
        end,
        desc = "Document symbols",
      },
      {
        "<leader>fd",
        function()
          require("telescope.builtin").diagnostics()
        end,
        desc = "Diagnostics",
      },
      {
        "<leader>fk",
        function()
          require("telescope.builtin").keymaps()
        end,
        desc = "Keymaps",
      },
    },
    config = function()
      local telescope = require("telescope")
      local actions = require("telescope.actions")

      telescope.setup({
        defaults = {
          prompt_prefix = "> ",
          selection_caret = "> ",
          path_display = { "smart" },
          file_ignore_patterns = { "node_modules", "%.git/", "__pycache__", "%.o", "%.a" },
          mappings = {
            i = {
              ["<C-j>"] = actions.move_selection_next,
              ["<C-k>"] = actions.move_selection_previous,
              ["<C-q>"] = actions.send_selected_to_qflist + actions.open_qflist,
              ["<Esc>"] = actions.close,
            },
          },
        },
        pickers = {
          find_files = { hidden = true },
          live_grep = { additional_args = { "--hidden" } },
        },
        extensions = {
          fzf = {
            fuzzy = true,
            override_generic_sorter = true,
            override_file_sorter = true,
            case_mode = "smart_case",
          },
          ["ui-select"] = require("telescope.themes").get_dropdown({}),
        },
      })

      pcall(telescope.load_extension, "fzf")
      pcall(telescope.load_extension, "ui-select")
    end,
  },

  -- ── File explorer ────────────────────────────────────────────────────────
  {
    "nvim-tree/nvim-tree.lua",
    cmd = { "NvimTreeToggle", "NvimTreeFocus", "NvimTreeFindFile" },
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = {
      disable_netrw = true,
      hijack_cursor = true,
      sync_root_with_cwd = true,
      update_focused_file = { enable = true },
      view = {
        width = 35,
        preserve_window_proportions = true,
      },
      renderer = {
        root_folder_label = false,
        highlight_git = true,
        indent_markers = { enable = true },
        icons = {
          show = {
            file = vim.g.have_nerd_font,
            folder = vim.g.have_nerd_font,
            git = vim.g.have_nerd_font,
          },
        },
      },
      filters = { dotfiles = false, custom = { "^%.git$" } },
      actions = { open_file = { quit_on_open = false } },
    },
  },

  -- ── Pairs, surrounds, autotag ────────────────────────────────────────────
  {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    opts = { check_ts = true },
  },
  {
    "kylechui/nvim-surround",
    version = "*",
    keys = {
      { "ys", desc = "Add surround" },
      { "ds", desc = "Delete surround" },
      { "cs", desc = "Change surround" },
      { "S", mode = "x", desc = "Surround visual selection" },
    },
    opts = {},
  },
  {
    "windwp/nvim-ts-autotag",
    ft = { "html", "javascript", "javascriptreact", "typescript", "typescriptreact", "astro", "xml" },
    opts = {},
  },

  -- ── Flash (f/t/s motions) ────────────────────────────────────────────────
  {
    "folke/flash.nvim",
    keys = {
      {
        "s",
        mode = { "n", "x", "o" },
        function()
          require("flash").jump()
        end,
        desc = "Flash jump",
      },
      {
        "S",
        mode = { "n", "x", "o" },
        function()
          require("flash").treesitter()
        end,
        desc = "Flash treesitter",
      },
      {
        "r",
        mode = "o",
        function()
          require("flash").remote()
        end,
        desc = "Remote flash",
      },
      {
        "<c-s>",
        mode = "c",
        function()
          require("flash").toggle()
        end,
        desc = "Toggle flash search",
      },
    },
    opts = {},
  },
}
