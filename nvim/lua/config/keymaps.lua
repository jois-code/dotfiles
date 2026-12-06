local map = vim.keymap.set

-- ── Editing ────────────────────────────────────────────────────────────────
map("n", "<Esc>", "<cmd>nohlsearch<cr>", { desc = "Clear search highlight" })

map("v", "<", "<gv", { desc = "Indent left" })
map("v", ">", ">gv", { desc = "Indent right" })

-- Alt+j/k move lines. On macOS enable Option-as-Alt in Ghostty
-- (macos-option-as-alt = true) or these will not reach Neovim.
map("n", "<A-j>", "<cmd>m .+1<cr>==", { desc = "Move line down" })
map("n", "<A-k>", "<cmd>m .-2<cr>==", { desc = "Move line up" })
map("v", "<A-j>", "<cmd>m '>+1<cr>gv=gv", { desc = "Move selection down" })
map("v", "<A-k>", "<cmd>m '<-2<cr>gv=gv", { desc = "Move selection up" })

map("v", "p", '"_dP', { desc = "Paste without yanking" })
map("n", "<C-d>", "<C-d>zz", { desc = "Scroll down (centered)" })
map("n", "<C-u>", "<C-u>zz", { desc = "Scroll up (centered)" })
map("n", "n", "nzzzv", { desc = "Next match (centered)" })
map("n", "N", "Nzzzv", { desc = "Previous match (centered)" })

-- ── Windows and buffers ────────────────────────────────────────────────────
-- <Cmd> works in terminal mode too, unlike the <C-w> prefix.
map({ "n", "t" }, "<C-h>", "<cmd>wincmd h<cr>", { desc = "Go to left window" })
map({ "n", "t" }, "<C-j>", "<cmd>wincmd j<cr>", { desc = "Go to lower window" })
map({ "n", "t" }, "<C-k>", "<cmd>wincmd k<cr>", { desc = "Go to upper window" })
map({ "n", "t" }, "<C-l>", "<cmd>wincmd l<cr>", { desc = "Go to right window" })

map("n", "<leader>bd", function()
  local cur = vim.api.nvim_get_current_buf()
  local listed = vim.tbl_filter(function(b)
    return vim.bo[b].buflisted and vim.api.nvim_buf_is_valid(b)
  end, vim.api.nvim_list_bufs())
  if #listed > 1 then
    vim.cmd("bprevious")
  else
    vim.cmd("enew")
  end
  pcall(vim.cmd, "bdelete " .. cur)
end, { desc = "Delete buffer (keep layout)" })
map("n", "<leader>bo", function()
  local cur = vim.api.nvim_get_current_buf()
  for _, b in ipairs(vim.api.nvim_list_bufs()) do
    if b ~= cur and vim.bo[b].buflisted then
      pcall(vim.cmd, "bdelete " .. b)
    end
  end
end, { desc = "Delete other buffers" })
map("n", "<leader>bn", "<cmd>enew<cr>", { desc = "New empty buffer" })

map("n", "<leader>w", function()
  if vim.bo.buftype ~= "" then
    vim.notify("Cannot save buffer (buftype=" .. vim.bo.buftype .. ")", vim.log.levels.WARN)
    return
  end
  vim.cmd.write()
end, { desc = "Save file" })
map("n", "<leader>q", "<cmd>quit<cr>", { desc = "Quit window" })
map("n", "<leader>Q", "<cmd>qa<cr>", { desc = "Quit all" })

map("n", "<leader>sv", "<cmd>vsplit<cr>", { desc = "Vertical split" })
map("n", "<leader>sh", "<cmd>split<cr>", { desc = "Horizontal split" })
map("n", "<leader>sc", "<cmd>close<cr>", { desc = "Close split" })
map("n", "<leader>so", "<cmd>only<cr>", { desc = "Close other splits" })
map("n", "<leader>se", "<C-w>=", { desc = "Equalize splits" })

-- ── Terminal and explorer ──────────────────────────────────────────────────
local terms = {}

local function open_float_win(buf, title)
  local width = math.floor(vim.o.columns * 0.85)
  local height = math.floor(vim.o.lines * 0.85)
  return vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = height,
    row = math.floor((vim.o.lines - height) / 2) - 1,
    col = math.floor((vim.o.columns - width) / 2),
    style = "minimal",
    border = "rounded",
    title = title and (" " .. title .. " ") or nil,
    title_pos = title and "center" or nil,
  })
end

local function open_term_win(buf, direction)
  if direction == "float" then
    return open_float_win(buf)
  elseif direction == "vertical" then
    vim.cmd("botright vsplit")
    vim.api.nvim_win_set_width(0, math.floor(vim.o.columns * 0.4))
  else
    vim.cmd("botright split")
    vim.api.nvim_win_set_height(0, 15)
  end

  local win = vim.api.nvim_get_current_win()
  vim.api.nvim_win_set_buf(win, buf)
  return win
end

local function toggle_term(id, direction, cmd)
  local state = terms[id]
  if state and state.win and vim.api.nvim_win_is_valid(state.win) then
    vim.api.nvim_win_close(state.win, true)
    state.win = nil
    return
  end

  if state and state.buf and vim.api.nvim_buf_is_valid(state.buf) then
    state.win = open_term_win(state.buf, direction)
    vim.cmd.startinsert()
    return
  end

  local buf = vim.api.nvim_create_buf(false, true)
  vim.bo[buf].bufhidden = "hide"
  local win = open_term_win(buf, direction)
  terms[id] = { buf = buf, win = win }

  vim.fn.jobstart(cmd or vim.o.shell, {
    term = true,
    on_exit = function()
      vim.schedule(function()
        local current = terms[id]
        if current and current.win and vim.api.nvim_win_is_valid(current.win) then
          vim.api.nvim_win_close(current.win, true)
        end
        if vim.api.nvim_buf_is_valid(buf) then
          vim.api.nvim_buf_delete(buf, { force = true })
        end
        terms[id] = nil
      end)
    end,
  })
  vim.cmd.startinsert()
end

map("t", "<Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })
map({ "n", "t" }, "<C-\\>", function()
  toggle_term("main", "horizontal")
end, { desc = "Toggle terminal" })
map("n", "<leader>tt", function()
  toggle_term("main", "horizontal")
end, { desc = "Toggle terminal" })
map("n", "<leader>tf", function()
  toggle_term("float", "float")
end, { desc = "Floating terminal" })
map("n", "<leader>tv", function()
  toggle_term("vertical", "vertical")
end, { desc = "Vertical terminal" })
map("n", "<leader>th", function()
  toggle_term("horizontal", "horizontal")
end, { desc = "Horizontal terminal" })
map("n", "<leader>tg", function()
  if vim.fn.executable("lazygit") == 0 then
    vim.notify("lazygit is not installed", vim.log.levels.WARN)
    return
  end
  toggle_term("lazygit", "float", "lazygit")
end, { desc = "Lazygit" })

map("n", "<leader>e", "<cmd>NvimTreeToggle<cr>", { desc = "Toggle file explorer" })

-- ── Quickfix ───────────────────────────────────────────────────────────────
map("n", "<leader>xo", "<cmd>copen<cr>", { desc = "Open quickfix" })
map("n", "<leader>xc", "<cmd>cclose<cr>", { desc = "Close quickfix" })
map("n", "]q", "<cmd>cnext<cr>", { desc = "Next quickfix item" })
map("n", "[q", "<cmd>cprev<cr>", { desc = "Previous quickfix item" })

-- ── Diagnostics ────────────────────────────────────────────────────────────
map("n", "<leader>d", vim.diagnostic.open_float, { desc = "Show line diagnostics" })
map("n", "]d", function()
  vim.diagnostic.jump({ count = 1 })
end, { desc = "Next diagnostic" })
map("n", "[d", function()
  vim.diagnostic.jump({ count = -1 })
end, { desc = "Previous diagnostic" })

-- ── Completion & Intellisense toggles ──────────────────────────────────────
map("n", "<leader>ti", function()
  vim.b.completion = vim.b.completion == false
  vim.notify("Completion " .. (vim.b.completion and "ON" or "OFF"), vim.log.levels.INFO)
end, { desc = "Toggle completion" })

map("n", "<leader>tI", function()
  local enabled = vim.g.intellisense_enabled == false
  vim.g.intellisense_enabled = enabled
  vim.diagnostic.enable(enabled)

  if vim.g.lsp_servers then
    vim.lsp.enable(vim.g.lsp_servers, enabled)
  end

  if enabled then
    local ok_lint, lint = pcall(require, "lint")
    if ok_lint then
      lint.try_lint()
    end
  end

  vim.notify("Intellisense " .. (enabled and "ON" or "OFF"), vim.log.levels.INFO)
end, { desc = "Toggle Intellisense (LSP, diagnostics, completion, lint)" })

-- ── LSP (buffer-local, set when a server attaches) ─────────────────────────
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("UserLspAttach", { clear = true }),
  callback = function(ev)
    local function bufmap(lhs, rhs, desc)
      map("n", lhs, rhs, { buffer = ev.buf, desc = desc })
    end

    bufmap("gd", vim.lsp.buf.definition, "Go to definition")
    bufmap("gD", vim.lsp.buf.declaration, "Go to declaration")
    bufmap("gR", vim.lsp.buf.references, "Show references")
    bufmap("gi", vim.lsp.buf.implementation, "Go to implementation")
    bufmap("gt", vim.lsp.buf.type_definition, "Go to type definition")
    bufmap("K", vim.lsp.buf.hover, "Hover documentation")
    bufmap("<leader>rn", vim.lsp.buf.rename, "Rename symbol")
    bufmap("<leader>ca", vim.lsp.buf.code_action, "Code action")
  end,
})

-- ── :KeyMap [filter] ────────────────────────────────────────────────────────
vim.api.nvim_create_user_command("KeyMap", function(cmd_opts)
  local query = (cmd_opts.args or ""):lower()
  local source_buf = vim.api.nvim_get_current_buf()
  local leader = vim.g.mapleader or "\\"
  local modes = { "n", "v", "x", "o", "i", "t", "c" }
  local entries = {}
  local seen = {}

  local function collect(raw_maps, mode, is_buf)
    for _, m in ipairs(raw_maps) do
      if m.desc and m.desc ~= "" and not m.lhs:match("^<Plug>") then
        local lhs = m.lhs
        if leader ~= "" and lhs:sub(1, #leader) == leader then
          lhs = "<leader>" .. lhs:sub(#leader + 1)
        end
        local key = mode .. "\0" .. lhs .. "\0" .. m.desc
        if not seen[key] then
          seen[key] = true
          local scope = is_buf and "[buf]" or "     "
          local line = string.format(" %-3s %-18s %s  %s", mode, lhs, scope, m.desc)
          if query == "" or line:lower():find(query, 1, true) then
            table.insert(entries, {
              is_leader = lhs:sub(1, 8) == "<leader>",
              is_buf = is_buf,
              mode = mode,
              lhs = lhs,
              line = line,
            })
          end
        end
      end
    end
  end

  for _, mode in ipairs(modes) do
    collect(vim.api.nvim_buf_get_keymap(source_buf, mode), mode, true)
    collect(vim.api.nvim_get_keymap(mode), mode, false)
  end

  table.sort(entries, function(a, b)
    if a.is_leader ~= b.is_leader then
      return a.is_leader
    end
    if a.is_buf ~= b.is_buf then
      return a.is_buf
    end
    if a.mode ~= b.mode then
      return a.mode < b.mode
    end
    return a.lhs < b.lhs
  end)

  local lines = {
    " Mode Key                Scope  Description   (q / <Esc> to close, / to search)",
    " " .. string.rep("─", 78),
  }
  for _, e in ipairs(entries) do
    table.insert(lines, e.line)
  end
  if #entries == 0 then
    table.insert(lines, " (no matching keymaps)")
  end

  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].modifiable = false
  vim.bo[buf].bufhidden = "wipe"
  local win = open_float_win(buf, query == "" and "Keymaps" or ("Keymaps: " .. cmd_opts.args))
  vim.wo[win].cursorline = true

  for _, close_key in ipairs({ "q", "<Esc>" }) do
    map("n", close_key, "<cmd>close<cr>", { buffer = buf, silent = true })
  end
end, { nargs = "?", desc = "Show active keymaps in a floating window" })
