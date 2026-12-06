# AGENTS.md

Guidance for AI coding agents working in `~/dotfiles`.

## Repository Purpose & Layout

This repository is a unified, cross-platform (**macOS** and **Ubuntu/Debian**) dotfiles setup:

- `nvim/` (`~/.config/nvim`) — Lean Neovim **0.12+** configuration:
  - `init.lua` — Leader (`Space`), Nerd Font flag (`vim.g.have_nerd_font`), `netrw` disable, Mason `PATH` setup, module imports
  - `lua/config/options.lua` — Editor options, SSH-aware clipboard (native with OSC 52 fallback), **16-color ANSI theme** (`opt.termguicolors = false` + `apply_ansi_theme()`), native `leadmultispace` indent guides, Treesitter folds
  - `lua/config/keymaps.lua` — Global editing/window/buffer keymaps, native `:terminal` toggle helper (`toggle_term`), `:KeyMap [filter]` floating cheat sheet, `LspAttach` buffer-local bindings
  - `lua/config/autocmds.lua` — Yank highlight, save-time trailing whitespace trim (skipping markdown), cursor restore, resize equalize, `q` close for utility buffers, terminal buffer cleanup
  - `lua/config/lazy.lua` — `lazy.nvim` bootstrap and performance/RTP config
  - `lua/plugins/ui.lua` — `lualine.nvim` and `bufferline.nvim` (transparent 16-color ANSI themes)
  - `lua/plugins/editor.lua` — `nvim-treesitter` (`main` branch) + `nvim-treesitter-textobjects`, `telescope.nvim` (+ `fzf-native`, `ui-select`), `nvim-tree.lua`, `nvim-autopairs`, `nvim-surround`, `nvim-ts-autotag`, `flash.nvim`
  - `lua/plugins/lsp.lua` — `mason.nvim`, `mason-lspconfig.nvim`, `nvim-lspconfig` (`vim.lsp.config`/`vim.lsp.enable`), `conform.nvim`, `nvim-lint`, `blink.cmp`
  - `lua/plugins/git.lua` — `gitsigns.nvim`, `diffview.nvim`
  - `lua/plugins/dap.lua` — `nvim-dap`, `nvim-dap-ui`, `mason-nvim-dap`, `nvim-dap-python`
  - `lua/plugins/test.lua` — `neotest`, `neotest-python`
  - `stylua.toml` — Lua formatting rules (2-space indent, width 120, double quotes, always call parentheses)
- `ghostty/config` (`~/.config/ghostty/config`) — Ghostty configuration (single source of truth for the terminal color theme)
- `foot/foot.ini` (`~/.config/foot/foot.ini`) — Wayland-native Linux terminal configuration (mirrors Ghostty's Aura 16-color palette)
- `tmux/.tmux.conf` (`~/.tmux.conf`) — tmux configuration (`C-g` prefix, ANSI transparent status bar, popups)
- `karabiner/karabiner.json` (`~/.config/karabiner/karabiner.json`) — macOS-only Karabiner-Elements config (`dev` + `gaming` profiles)
- `aerospace/.aerospace.toml` (`~/.aerospace.toml`) — macOS-only AeroSpace tiling window manager config (`cmd-ctrl` bindings)
- `zsh/.zshenv`, `zsh/.zprofile`, `zsh/.zshrc` (`~/.zshenv`, `~/.zprofile`, `~/.zshrc`) — Cross-platform zsh startup & interactive setup
- `starship/starship.toml` (`~/.config/starship.toml`) — Starship prompt configuration
- `git/.gitconfig`, `git/.gitignore_global` (`~/.gitconfig`, `~/.gitignore_global`) — Cross-platform Git config & global ignores (with `~/.gitconfig.local` include)
- `install.sh` — Idempotent cross-platform bootstrap and symlink script (`--links-only` supported)
- `.gitignore` — Ignores `.DS_Store`, `*.local`, `*.bak.*`, `.zsh_history`, `.zcompdump*`, `karabiner/automatic_backups/`, `nvim.log`
- `COMMANDS.md` — Full shortcut cheat sheet across Karabiner, Ghostty, zsh, tmux, and Neovim
- `README.md` — Bootstrap, structure, and overview

## Architectural Rules (Preserve Unless Explicitly Asked)

1. **Single-source Ghostty 16-color theme:**
   - Neovim intentionally uses `opt.termguicolors = false` with `apply_ansi_theme()` (`nvim/lua/config/options.lua`) and transparent 16-color ANSI themes for `lualine` and `bufferline` (`nvim/lua/plugins/ui.lua`).
   - `tmux/.tmux.conf` uses `bg=default,fg=default` and ANSI palette names (`blue`, `cyan`, `brightblack`, etc.).
   - **Do not** re-enable `termguicolors = true`, add RGB colorscheme plugins, or hardcode hex colors in tmux/Neovim—switching `theme = ...` in `ghostty/config` must keep updating all three automatically.
   - `foot/foot.ini` mirrors Ghostty's Aura palette for Linux/Wayland VMs; if you change `theme = ...` in `ghostty/config`, update `foot/foot.ini` `[colors]` to match.
2. **Keep the Neovim setup lean and unified:**
   - Prefer Neovim 0.12 built-ins over plugins (`gc` commenting, `vim.lsp.config`/`vim.lsp.enable`, `:terminal` helpers, `leadmultispace` indent guides, `:KeyMap`).
   - Lazy-load plugins via `keys`, `cmd`, `ft`, or `InsertEnter`/`BufReadPre` wherever possible.
   - Guard external CLI tools (`rg`, `fd`, `lazygit`) with `vim.fn.executable(...)` and buffer writes (`<leader>w`) against `vim.bo.buftype ~= ""`.
   - Do **not** recreate `nvim/ghostty-config/` or `nvim/tmux-config/`; Ghostty and tmux configs live at `ghostty/` and `tmux/`.
   - Never leave stray `nvim.log` untracked in `~/dotfiles` or `~/dotfiles/nvim`.
3. **Cross-app keybinding boundaries:**
   - **tmux prefix:** `C-g` (`Caps+g` via Karabiner-Elements). Do **not** bind `<C-g>` in Neovim.
   - **Shell word navigation:** `Alt+Left` and `Alt+Right` (`esc:b`/`esc:f` in Ghostty) must remain unbound in tmux, Neovim, and AeroSpace, and `zsh/.zshrc` must keep `bindkey -e` so shell word navigation works even with `EDITOR=nvim`.
   - **AeroSpace (macOS):** Global window manager hotkeys use `cmd-ctrl` (leaving `alt` free for tmux `M-1..9`, `M-[`, `M-]` and Neovim `<A-j>`/`<A-k>`).
   - **tmux root binds:** `M-1..9`, `M-[`, `M-]` belong to tmux window switching.
   - **Neovim:** `<A-j>`/`<A-k>` move lines/selections; `<C-h/j/k/l>` navigate Neovim splits; `<C-Space>` triggers `blink.cmp`.
4. **Cross-platform, portable, and secret-free shell/install configs:**
   - Never commit API keys, tokens, or personal credentials; store machine-local secrets in untracked `~/.zshrc.local`.
   - Never hardcode `/Users/<username>` paths; use `$HOME` and `typeset -U path PATH` to avoid duplicate `PATH` entries.
   - Guard macOS-only paths/tools (`brew`, Android SDK, Obsidian, `.lmstudio`, `ls -G`) with `$OSTYPE == darwin*` and `-d` checks, and guard optional CLI tools (`starship`, `atuin`, `eza`, `fd`/`fdfind`) with `command -v`.
   - Keep `install.sh` idempotent on both macOS and Ubuntu/Debian, and update `COMMANDS.md` / `README.md` when shortcuts or layout change.

## Verification Commands

Run after edits:

```sh
# 1. Validate install.sh and zsh scripts
bash -n install.sh
command -v shellcheck >/dev/null && shellcheck install.sh || true
zsh -n zsh/.zshenv zsh/.zprofile zsh/.zshrc
zsh -i -c exit

# 2. Validate Neovim Lua syntax, options/keymaps/autocmds, plugin tables, and lazy-lock.json
(cd nvim && nvim --headless -u NONE -c 'lua vim.g.mapleader=" "; vim.opt.rtp:prepend("."); for _, f in ipairs(vim.fn.glob("**/*.lua", false, true)) do assert(loadfile(f)) end; require("config.options"); require("config.keymaps"); require("config.autocmds"); for _, f in ipairs(vim.fn.glob("lua/plugins/*.lua", false, true)) do assert(type(dofile(f)) == "table") end; print("OK")' -c 'qa!')
python3 -m json.tool nvim/lazy-lock.json >/dev/null
python3 -m json.tool karabiner/karabiner.json >/dev/null

# 3. Validate Ghostty config (macOS)
/Applications/Ghostty.app/Contents/MacOS/ghostty +validate-config --config-file=ghostty/config 2>/dev/null || /Applications/Ghostty.app/Contents/MacOS/ghostty +validate-config

# 4. Validate tmux config syntax
tmux -L testcfg -f tmux/.tmux.conf new-session -d -s val "sleep 2" && tmux -L testcfg kill-server

# 5. Validate Git config parsing
git config --file git/.gitconfig --list >/dev/null

# 6. Validate foot config (Linux)
command -v foot >/dev/null && foot -C || true
```
