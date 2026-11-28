local opt = vim.opt

-- ── Clipboard ──────────────────────────────────────────────────────────────
-- Prefer a local native provider (pbcopy on macOS, wl-copy/xclip/xsel on
-- Linux with an active display). Over SSH or in headless sessions, fall back to
-- OSC 52, which Ghostty and Kitty support.
local function has_native_clipboard()
  if vim.env.SSH_CONNECTION or vim.env.SSH_TTY then
    return false
  end
  if vim.uv.os_uname().sysname == "Darwin" then
    return vim.fn.executable("pbcopy") == 1
  end
  if vim.env.WAYLAND_DISPLAY and vim.fn.executable("wl-copy") == 1 then
    return true
  end
  if vim.env.DISPLAY and (vim.fn.executable("xclip") == 1 or vim.fn.executable("xsel") == 1) then
    return true
  end
  return false
end

if not has_native_clipboard() then
  local ok, osc52 = pcall(require, "vim.ui.clipboard.osc52")
  if ok then
    vim.g.clipboard = {
      name = "OSC 52",
      copy = { ["+"] = osc52.copy("+"), ["*"] = osc52.copy("*") },
      paste = { ["+"] = osc52.paste("+"), ["*"] = osc52.paste("*") },
    }
  end
end

opt.clipboard = "unnamedplus"

-- ── Editing ────────────────────────────────────────────────────────────────
opt.tabstop = 4
opt.shiftwidth = 4
opt.expandtab = true
opt.smartindent = true
opt.breakindent = true
opt.undofile = true
opt.swapfile = false
opt.backup = false
opt.updatetime = 200
opt.timeoutlen = 200
opt.confirm = true

-- ── Search ─────────────────────────────────────────────────────────────────
opt.ignorecase = true
opt.smartcase = true
opt.hlsearch = false
opt.incsearch = true

-- ── UI ─────────────────────────────────────────────────────────────────────
-- Use Ghostty's 16-color ANSI palette so switching Ghostty themes updates
-- Ghostty, tmux, and Neovim together automatically.
opt.termguicolors = false
vim.cmd.colorscheme("default")

local function apply_ansi_theme()
  local hl = vim.api.nvim_set_hl
  local groups = {
    Normal = { ctermbg = "NONE", ctermfg = "NONE" },
    NormalNC = { ctermbg = "NONE", ctermfg = "NONE" },
    NormalFloat = { ctermbg = "NONE", ctermfg = "NONE" },
    FloatBorder = { ctermfg = 4, ctermbg = "NONE" },
    SignColumn = { ctermbg = "NONE" },
    WinSeparator = { ctermfg = 8, ctermbg = "NONE" },
    LineNr = { ctermfg = 8 },
    CursorLine = { ctermbg = "NONE" },
    CursorLineNr = { ctermfg = 3, bold = true },
    NonText = { ctermfg = 8 },
    EndOfBuffer = { ctermfg = 8 },
    Whitespace = { ctermfg = 8 },
    Visual = { reverse = true },
    Search = { ctermbg = 3, ctermfg = 0 },
    IncSearch = { ctermbg = 11, ctermfg = 0, bold = true },
    CurSearch = { link = "IncSearch" },
    Pmenu = { ctermbg = "NONE", ctermfg = "NONE" },
    PmenuSel = { reverse = true, bold = true },
    TabLine = { ctermfg = 8, ctermbg = "NONE" },
    TabLineFill = { ctermbg = "NONE" },
    TabLineSel = { ctermfg = 6, ctermbg = "NONE", bold = true },
    Comment = { ctermfg = 8, italic = true },
    Constant = { ctermfg = 3 },
    String = { ctermfg = 2 },
    Number = { ctermfg = 3 },
    Boolean = { ctermfg = 3 },
    Identifier = { ctermfg = 4 },
    Function = { ctermfg = 6, bold = true },
    Statement = { ctermfg = 5, italic = true },
    Keyword = { ctermfg = 5, italic = true },
    Operator = { ctermfg = 6 },
    PreProc = { ctermfg = 5 },
    Type = { ctermfg = 3 },
    Special = { ctermfg = 6 },
    Delimiter = { ctermfg = 7 },
    DiagnosticError = { ctermfg = 1 },
    DiagnosticWarn = { ctermfg = 3 },
    DiagnosticInfo = { ctermfg = 6 },
    DiagnosticHint = { ctermfg = 4 },
    DiffAdd = { ctermfg = 2, ctermbg = "NONE" },
    DiffChange = { ctermfg = 3, ctermbg = "NONE" },
    DiffDelete = { ctermfg = 1, ctermbg = "NONE" },
    GitSignsAdd = { ctermfg = 2 },
    GitSignsChange = { ctermfg = 3 },
    GitSignsDelete = { ctermfg = 1 },
  }
  for name, val in pairs(groups) do
    hl(0, name, val)
  end
end

apply_ansi_theme()
vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("UserAnsiTheme", { clear = true }),
  callback = apply_ansi_theme,
})
opt.mouse = "a"
opt.number = true
opt.relativenumber = true
opt.cursorline = true
opt.signcolumn = "yes"
opt.wrap = false
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.showmode = false
opt.cmdheight = 1
opt.pumheight = 10
opt.splitright = true
opt.splitbelow = true
opt.laststatus = 3
opt.fillchars:append({ eob = " " })
opt.list = true
opt.listchars = { tab = "  ", leadmultispace = "│   " }

-- ── Folds (tree-sitter) ────────────────────────────────────────────────────
opt.foldmethod = "expr"
opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
opt.foldenable = false
opt.foldlevel = 99
