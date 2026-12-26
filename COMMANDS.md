# Commands & Shortcuts Cheat Sheet

Stack: **Ghostty / foot + tmux + Neovim + zsh/Starship** (+ **Karabiner-Elements** and **AeroSpace** on macOS).  
Switch `theme = ...` in [ghostty/config](ghostty/config) (`Cmd+Shift+,` to reload) and Ghostty, tmux, and Neovim all update together via the 16-color ANSI palette.

---

## 1. Karabiner-Elements (`karabiner/karabiner.json` → `~/.config/karabiner/karabiner.json`, macOS `dev` profile)

| Key | Behavior |
| --- | --- |
| Tap `Caps Lock` | `Esc` |
| Hold `Caps Lock` + key | `Ctrl` (`left_control`) |
| `gaming` profile | All keys unmodified |

### AeroSpace (`aerospace/.aerospace.toml` → `~/.aerospace.toml`, macOS)

Modifier is `cmd-ctrl` (`Cmd + Caps-hold`) so `Option` stays free for tmux and Neovim.

| Shortcut | Action |
| --- | --- |
| `cmd-ctrl + Enter` | Open new Ghostty window |
| `cmd-ctrl + h/j/k/l` | Focus left / down / up / right window |
| `cmd-ctrl-shift + h/j/k/l` | Move window left / down / up / right |
| `cmd-ctrl + 1..9` | Switch to workspace 1–9 (`1–5` BenQ/main, `6–9` built-in) |
| `cmd-ctrl-shift + 1..9` | Move window to workspace 1–9 |
| `cmd-ctrl + /` / `,` | Toggle tiles / accordion layout |
| `cmd-ctrl + f` / `cmd-ctrl-shift + f` | Fullscreen / toggle floating vs tiling |
| `cmd-ctrl + -` / `=` | Resize window `-50` / `+50` |
| `cmd-ctrl + Tab` / `cmd-ctrl-shift + Tab` | Previous workspace / move workspace to next monitor |
| `cmd-ctrl + m` | Focus next monitor |
| `cmd-ctrl + ;` | Enter service mode (`Esc` reload, `r` flatten, `f` float, `Backspace` close others, `h/j/k/l` join) |

---

## 2. Ghostty (`ghostty/config` → `~/.config/ghostty/config`)

| Shortcut | Action |
| --- | --- |
| `Cmd + ~` | Toggle dropdown **Quick Terminal** anywhere on macOS |
| `Cmd + Shift + ,` | Reload Ghostty config live |
| `Cmd + Shift + E` | Open Ghostty config in editor |
| `Option + Left` / `Right` | Jump backward / forward one word in shell input |
| `Option` | Acts as `Alt` (`M-`) for tmux and Neovim |

---

## 3. foot (`foot/foot.ini` → `~/.config/foot/foot.ini`, Linux/Wayland)

foot is the Wayland-native terminal used on the Linux VM instead of Ghostty. It mirrors the Ghostty theme (Aura) so colors stay consistent across terminals, tmux, and Neovim.

| Shortcut | Action |
| --- | --- |
| `Control+Shift+c` | Copy selection to clipboard |
| `Control+Shift+v` | Paste from clipboard |
| `Shift+Insert` | Paste from primary selection |
| `Control+Shift+n` | Spawn a new terminal |
| `Control+Shift+r` | Start scrollback search |
| `Control+plus` / `Control+minus` | Increase / decrease font size |
| `Control+0` | Reset font size |
| `Alt+Left` / `Right` | Jump backward / forward one word in shell input |
| `Alt` | Acts as `Meta` (`M-`) for tmux and Neovim |

Reload config: edit `foot/foot.ini` and open a new `foot` window (or restart `foot`; existing windows do not live-reload).

---

## 4. Shell (`zsh/.zshrc`, `zsh/.zprofile`, `zsh/.zshenv`, `starship/starship.toml`)

| Shortcut / Alias | Action |
| --- | --- |
| `Option + Left` / `Right` | Backward / forward word (Emacs line editing kept active) |
| `Ctrl + R` | `atuin` searchable command history |
| `Ctrl + T` / `Alt + C` | `fzf` file picker / directory jump (powered by `fd`/`fdfind`) |
| `ls` / `ll` / `la` / `lt` | `eza` icons + directories first (`ls -G` / `--color=auto` fallback) |
| `vim` | Opens `nvim` (`EDITOR=nvim`, `VISUAL=nvim`) |
| `journal` | Jump to Obsidian Daily Journal (macOS, when vault exists) |

---

## 5. tmux (`tmux/.tmux.conf` → `~/.tmux.conf`)

**Prefix:** `Caps + g` (`C-g`). Tap `Caps + g` twice to pass literal `Ctrl+g` to an app.

### No prefix needed
| Shortcut | Action |
| --- | --- |
| `Option + 1..9` | Jump directly to tmux window 1–9 |
| `Option + [` / `]` | Previous / next tmux window |
| `F12` (`Fn + F12` on Mac) | Toggle outer tmux off/on for nested SSH tmux (status bar turns red with `OFF`) |

### After `prefix` (`Caps + g`, release)
| Shortcut | Action |
| --- | --- |
| `\` / `-` | Vertical / horizontal split in current directory |
| `c` | New window in `~/` |
| `h / j / k / l` | Move between panes (repeatable) |
| `H / J / K / L` | Resize panes by 5 (repeatable) |
| `z` | Zoom / unzoom active pane fullscreen |
| `Space` | Cycle pane layouts (vertical ↔ horizontal ↔ tiled) |
| `{` / `}` | Swap current pane backward / forward |
| `Tab` | Switch to last active window |
| `t` | Floating 85%×85% scratch shell in current directory |
| `g` | Floating 85%×85% `lazygit` popup in current directory |
| `r` | Reload `~/.tmux.conf` |
| `s` / `w` | Session / window picker tree |
| `d` | Detach session |
| `[` → `v` / `y` | Vi copy mode → visual select → yank to clipboard |

---

## 6. Neovim (`nvim/` → `~/.config/nvim`)

**Leader:** `Space`  
Run **`:KeyMap [filter]`** inside Neovim anytime (e.g. `:KeyMap git`) to browse all active keymaps in a floating window.

### Core, Windows & Buffers
| Shortcut / Command | Action |
| --- | --- |
| `:KeyMap [filter]` | Open searchable keymap float (`q` / `<Esc>` close, `/` search) |
| `<Esc>` | Clear search highlight (Normal) / exit terminal mode (Terminal) |
| `<C-h / j / k / l>` | Move between Neovim splits (Normal & Terminal mode) |
| `<C-w> H / J / K / L` | Move active Neovim split to far left / bottom / top / right |
| `<C-w> x` / `r` | Swap / rotate Neovim splits |
| `<C-d>` / `<C-u>` | Scroll half-page down / up (centered) |
| `n` / `N` | Next / previous search match (centered) |
| `<A-j>` / `<A-k>` | Move current line / visual selection down / up |
| `<` / `>` (Visual) | Indent left / right without losing selection |
| `p` (Visual) | Paste without overwriting yank register |
| `<Tab>` / `<S-Tab>` | Next / previous buffer (bufferline) |
| `<leader>bp` | Pin / unpin buffer |
| `<leader>bd` / `<leader>bo` / `<leader>bn` | Delete buffer (keep layout) / delete others / new buffer |
| `<leader>w` / `<leader>q` / `<leader>Q` | Save (`buftype`-safe) / quit window / quit all |
| `<leader>sv` / `sh` / `sc` / `so` / `se` | Vertical / horizontal / close / close others / equalize splits |
| `<leader>e` | Toggle `nvim-tree` file explorer |
| `<leader>xo` / `xc`, `]q` / `[q` | Open / close quickfix, next / prev quickfix item |
| `q` | Close `help`, `qf`, `man`, and `checkhealth` windows |

### Fuzzy Finding, Motions & Editing
| Shortcut | Action |
| --- | --- |
| `<leader>ff` / `<leader>fg` | Telescope find files (`fd`) / live grep (`rg`, C-sorted) |
| `<leader>fb` / `<leader>fr` | Telescope buffers / recent files |
| `<leader>fc` / `<leader>fs` | Grep word under cursor / LSP document symbols |
| `<leader>fd` / `<leader>fk` / `<leader>fh` | Telescope diagnostics / keymaps / help tags |
| `<C-j>` / `<C-k>` / `<C-q>` (Telescope) | Next / prev result / send selected to quickfix |
| `s` / `S` / `r` (op) / `<C-s>` (cmd) | `flash.nvim` jump / treesitter node / remote op / toggle search |
| `gc` / `gcc` | Toggle comment / line comment (Neovim 0.12 built-in) |
| `ys` / `ds` / `cs` / `S` (Visual) | `nvim-surround` add / delete / change / visual surround |
| `af`/`if`, `ac`/`ic`, `aa`/`ia` | Select function / class / parameter (Treesitter) |
| `]f`/`[f`, `]c`/`[c` | Jump to next / previous function or class |

### LSP, Completion & Formatting
| Shortcut | Action |
| --- | --- |
| `gd` / `gD` / `gR` / `gi` / `gt` | Definition / declaration / references / implementation / type def |
| `K` | Hover documentation |
| `<leader>rn` / `<leader>ca` / `<leader>cf` | Rename symbol / code action / format buffer (`conform.nvim`) |
| `<leader>d`, `]d` / `[d` | Line diagnostics float, next / prev diagnostic |
| `<leader>ti` | Toggle completion per buffer |
| `<leader>tI` | Toggle Intellisense globally (LSP, diagnostics, completion, lint) |
| `<C-Space>` (Insert) | Trigger/toggle `blink.cmp` menu & docs |
| `<CR>` / `<Tab>` / `<S-Tab>` / `<C-e>` | Accept / next+snippet forward / prev+snippet back / cancel |
| `<C-f>` / `<C-b>` (Insert) | Scroll completion docs down / up |

### Git, Built-in Terminals, Debug & Tests
| Shortcut | Action |
| --- | --- |
| `]h` / `[h`, `ih` (Visual/Op) | Next / prev git hunk, select hunk textobject |
| `<leader>gp` / `gs` / `gr` / `gu` | Preview / stage (also Visual) / reset / undo staged hunk |
| `<leader>gS` / `gR` / `gb` | Stage buffer / reset buffer / toggle inline git blame |
| `<leader>gd` / `gD` | Diff current buffer / diff against last commit |
| `<leader>gv` / `gV` / `gh` / `gH` | Diffview open / close / current file history / repo history |
| `<C-\>`, `<leader>tt` / `tf` / `tv` / `th` / `tg` | Native Neovim toggle / float / vertical / horizontal terminal / `lazygit` |
| `<leader>Db` / `Dc` / `Di` / `Do` / `DO` / `Dr` / `Du` | Breakpoint / continue / step into / over / out / REPL / Debug UI |
| `<leader>Tr` / `Tf` / `Ts` / `To` | Run nearest test / file tests / summary / test output |
