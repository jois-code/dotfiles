-- lua/plugins/ui.lua
return {
  -- ── Statusline ───────────────────────────────────────────────────────────
  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = function()
      local function lsp_clients()
        local clients = vim.lsp.get_clients({ bufnr = 0 })
        if #clients == 0 then
          return ""
        end
        return "LSP:"
          .. table.concat(
            vim.tbl_map(function(c)
              return c.name
            end, clients),
            ","
          )
      end

      local ansi_theme = {
        normal = {
          a = { fg = 4, bg = "NONE", gui = "bold" },
          b = { fg = 7, bg = "NONE" },
          c = { fg = 7, bg = "NONE" },
        },
        insert = { a = { fg = 2, bg = "NONE", gui = "bold" } },
        visual = { a = { fg = 5, bg = "NONE", gui = "bold" } },
        replace = { a = { fg = 1, bg = "NONE", gui = "bold" } },
        command = { a = { fg = 3, bg = "NONE", gui = "bold" } },
        terminal = { a = { fg = 6, bg = "NONE", gui = "bold" } },
        inactive = {
          a = { fg = 8, bg = "NONE" },
          b = { fg = 8, bg = "NONE" },
          c = { fg = 8, bg = "NONE" },
        },
      }

      return {
        options = {
          icons_enabled = vim.g.have_nerd_font,
          theme = ansi_theme,
          globalstatus = true,
          component_separators = { left = "", right = "" },
          section_separators = { left = "", right = "" },
        },
        sections = {
          lualine_a = { "mode" },
          lualine_b = { "branch", "diff", "diagnostics" },
          lualine_c = { { "filename", path = 1 } },
          lualine_x = { lsp_clients, "encoding", "fileformat", "filetype" },
          lualine_y = { "progress" },
          lualine_z = { "location" },
        },
        extensions = { "nvim-tree", "quickfix" },
      }
    end,
  },

  -- ── Bufferline ───────────────────────────────────────────────────────────
  {
    "akinsho/bufferline.nvim",
    event = "VeryLazy",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    keys = {
      { "<Tab>", "<cmd>BufferLineCycleNext<cr>", desc = "Next buffer" },
      { "<S-Tab>", "<cmd>BufferLineCyclePrev<cr>", desc = "Previous buffer" },
      { "<leader>bp", "<cmd>BufferLineTogglePin<cr>", desc = "Pin/Unpin buffer" },
    },
    opts = function()
      local ansi_hl = {
        fill = { ctermbg = "NONE" },
        background = { ctermfg = 8, ctermbg = "NONE" },
        buffer_visible = { ctermfg = 7, ctermbg = "NONE" },
        buffer_selected = { ctermfg = 6, ctermbg = "NONE", bold = true, italic = false },
        numbers = { ctermfg = 8, ctermbg = "NONE" },
        numbers_visible = { ctermfg = 7, ctermbg = "NONE" },
        numbers_selected = { ctermfg = 6, ctermbg = "NONE", bold = true },
        diagnostic = { ctermfg = 8, ctermbg = "NONE" },
        diagnostic_visible = { ctermfg = 7, ctermbg = "NONE" },
        diagnostic_selected = { ctermfg = 6, ctermbg = "NONE", bold = true },
        hint = { ctermfg = 4, ctermbg = "NONE" },
        hint_visible = { ctermfg = 4, ctermbg = "NONE" },
        hint_selected = { ctermfg = 4, ctermbg = "NONE", bold = true },
        hint_diagnostic = { ctermfg = 4, ctermbg = "NONE" },
        hint_diagnostic_visible = { ctermfg = 4, ctermbg = "NONE" },
        hint_diagnostic_selected = { ctermfg = 4, ctermbg = "NONE", bold = true },
        info = { ctermfg = 6, ctermbg = "NONE" },
        info_visible = { ctermfg = 6, ctermbg = "NONE" },
        info_selected = { ctermfg = 6, ctermbg = "NONE", bold = true },
        info_diagnostic = { ctermfg = 6, ctermbg = "NONE" },
        info_diagnostic_visible = { ctermfg = 6, ctermbg = "NONE" },
        info_diagnostic_selected = { ctermfg = 6, ctermbg = "NONE", bold = true },
        warning = { ctermfg = 3, ctermbg = "NONE" },
        warning_visible = { ctermfg = 3, ctermbg = "NONE" },
        warning_selected = { ctermfg = 3, ctermbg = "NONE", bold = true },
        warning_diagnostic = { ctermfg = 3, ctermbg = "NONE" },
        warning_diagnostic_visible = { ctermfg = 3, ctermbg = "NONE" },
        warning_diagnostic_selected = { ctermfg = 3, ctermbg = "NONE", bold = true },
        error = { ctermfg = 1, ctermbg = "NONE" },
        error_visible = { ctermfg = 1, ctermbg = "NONE" },
        error_selected = { ctermfg = 1, ctermbg = "NONE", bold = true },
        error_diagnostic = { ctermfg = 1, ctermbg = "NONE" },
        error_diagnostic_visible = { ctermfg = 1, ctermbg = "NONE" },
        error_diagnostic_selected = { ctermfg = 1, ctermbg = "NONE", bold = true },
        modified = { ctermfg = 3, ctermbg = "NONE" },
        modified_visible = { ctermfg = 3, ctermbg = "NONE" },
        modified_selected = { ctermfg = 3, ctermbg = "NONE" },
        duplicate = { ctermfg = 8, ctermbg = "NONE", italic = true },
        duplicate_visible = { ctermfg = 7, ctermbg = "NONE", italic = true },
        duplicate_selected = { ctermfg = 6, ctermbg = "NONE", italic = true },
        separator = { ctermfg = 8, ctermbg = "NONE" },
        separator_visible = { ctermfg = 8, ctermbg = "NONE" },
        separator_selected = { ctermfg = 6, ctermbg = "NONE" },
        indicator_visible = { ctermfg = 8, ctermbg = "NONE" },
        indicator_selected = { ctermfg = 6, ctermbg = "NONE", bold = true },
        pick = { ctermfg = 1, ctermbg = "NONE", bold = true },
        pick_visible = { ctermfg = 1, ctermbg = "NONE", bold = true },
        pick_selected = { ctermfg = 1, ctermbg = "NONE", bold = true },
        offset_separator = { ctermfg = 8, ctermbg = "NONE" },
        trunc_marker = { ctermfg = 8, ctermbg = "NONE" },
        tab = { ctermfg = 8, ctermbg = "NONE" },
        tab_selected = { ctermfg = 6, ctermbg = "NONE", bold = true },
        tab_separator = { ctermfg = 8, ctermbg = "NONE" },
        tab_separator_selected = { ctermfg = 6, ctermbg = "NONE" },
      }

      return {
        options = {
          mode = "buffers",
          themable = true,
          color_icons = false,
          diagnostics = "nvim_lsp",
          diagnostics_indicator = function(_, _, diag)
            local icons = vim.g.have_nerd_font and { error = " ", warning = " " } or { error = "E:", warning = "W:" }
            local ret = (diag.error and icons.error .. diag.error .. " " or "")
              .. (diag.warning and icons.warning .. diag.warning or "")
            return vim.trim(ret)
          end,
          show_buffer_icons = vim.g.have_nerd_font,
          show_buffer_close_icons = false,
          show_close_icon = false,
          separator_style = "thin",
          always_show_bufferline = false,
          offsets = {
            { filetype = "NvimTree", text = "File Explorer", text_align = "center", separator = true },
          },
        },
        highlights = ansi_hl,
      }
    end,
  },
}
