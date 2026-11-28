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
}
