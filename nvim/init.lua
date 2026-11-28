-- ~/.config/nvim/init.lua
-- Lean Neovim config for macOS + Linux, tuned for the Ghostty terminal.
-- Requirements and keymaps: see README.md

vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Set to false if your terminal font is not Nerd Font patched.
vim.g.have_nerd_font = true

-- nvim-tree replaces netrw.
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- Mason-installed binaries (LSPs, formatters, linters) must be on PATH.
local mason_bin = vim.fn.stdpath("data") .. "/mason/bin"
if not vim.env.PATH:find(mason_bin, 1, true) then
  vim.env.PATH = mason_bin .. ":" .. vim.env.PATH
end

require("config.options")
require("config.keymaps")
require("config.autocmds")
require("config.lazy")
