local augroup = vim.api.nvim_create_augroup
local autocmd = vim.api.nvim_create_autocmd
local map = vim.keymap.set

-- Briefly highlight yanked text.
autocmd("TextYankPost", {
  group = augroup("UserHighlightYank", { clear = true }),
  callback = function()
    vim.hl.on_yank({ timeout = 200 })
  end,
})

-- Trim trailing whitespace on save, but keep Markdown hard line breaks.
autocmd("BufWritePre", {
  group = augroup("UserTrimWhitespace", { clear = true }),
  callback = function()
    if vim.bo.filetype == "markdown" then
      return
    end
    local view = vim.fn.winsaveview()
    vim.cmd([[silent! keeppatterns %s/\s\+$//e]])
    vim.fn.winrestview(view)
  end,
})

-- Restore the cursor when reopening a file.
autocmd("BufReadPost", {
  group = augroup("UserRestoreCursor", { clear = true }),
  callback = function()
    local mark = vim.api.nvim_buf_get_mark(0, '"')
    local lines = vim.api.nvim_buf_line_count(0)
    if mark[1] > 0 and mark[1] <= lines then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- Keep splits balanced when the terminal is resized.
autocmd("VimResized", {
  group = augroup("UserResizeSplits", { clear = true }),
  callback = function()
    vim.cmd("tabdo wincmd =")
  end,
})

-- Close utility windows with q.
autocmd("FileType", {
  group = augroup("UserCloseWithQ", { clear = true }),
  pattern = { "help", "qf", "man", "checkhealth" },
  callback = function(ev)
    map("n", "q", "<cmd>close<cr>", { buffer = ev.buf, silent = true })
  end,
})

-- Terminals don't need line numbers, a sign column, or buffer-list cycling.
autocmd("TermOpen", {
  group = augroup("UserTerminalOptions", { clear = true }),
  callback = function()
    vim.opt_local.number = false
    vim.opt_local.relativenumber = false
    vim.opt_local.signcolumn = "no"
    vim.opt_local.buflisted = false
  end,
})
