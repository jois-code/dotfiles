# dotfiles

Unified, cross-platform (**macOS** and **Ubuntu/Debian**) configuration for **zsh**, **Starship**, **Ghostty**, **tmux**, **Neovim 0.12+**, **Karabiner-Elements**, and **AeroSpace** (macOS).

## Layout

```text
~/dotfiles/
├── nvim/                   Neovim 0.12+ config (~/.config/nvim)
│   ├── init.lua            Leader, Nerd Font flag, netrw disable, Mason PATH
│   ├── lazy-lock.json      Pinned plugin versions
│   ├── stylua.toml         Lua formatting rules
│   └── lua/
│       ├── config/         options.lua, keymaps.lua, autocmds.lua, lazy.lua
│       └── plugins/        ui.lua, editor.lua, lsp.lua, git.lua, dap.lua, test.lua
├── foot/
│   └── foot.ini            foot terminal config (~/.config/foot/foot.ini, Linux/Wayland)
├── ghostty/
│   └── config              Ghostty terminal config (~/.config/ghostty/config)
├── tmux/
│   └── .tmux.conf          tmux config (~/.tmux.conf)
├── karabiner/
│   └── karabiner.json      Karabiner-Elements profiles (~/.config/karabiner/karabiner.json, macOS)
├── aerospace/
│   └── .aerospace.toml     AeroSpace tiling WM config (~/.aerospace.toml, macOS)
├── zsh/
│   ├── .zshenv             PATH deduplication, EDITOR/VISUAL, user-local bins (~/.zshenv)
│   ├── .zprofile           Login shell env, Homebrew, macOS SDK/tool paths (~/.zprofile)
│   └── .zshrc              Interactive zsh config, cached compinit, aliases, plugins (~/.zshrc)
├── starship/
│   └── starship.toml       Starship prompt config (~/.config/starship.toml)
├── git/
│   ├── .gitconfig          Global Git config (~/.gitconfig)
│   └── .gitignore_global   Global Git ignore patterns (~/.gitignore_global)
├── install.sh              Idempotent cross-platform bootstrap + symlink script
├── .gitignore              Ignores .DS_Store, *.local, .zsh_history, automatic_backups, nvim.log
├── COMMANDS.md             Full shortcut cheat sheet across all tools
├── AGENTS.md               Architecture rules & verification commands
└── README.md               This file
```

## Quick Start

```sh
git clone <your-repo-url> ~/dotfiles
cd ~/dotfiles
./install.sh
```

Useful flags:

- `./install.sh --links-only` — Only create/refresh symlinks (skips package installation, login shell prompt, and Lazy sync).
- `./install.sh --sync-nvim` — Also run `nvim --headless "+Lazy! sync" +qa` non-interactively.
- `./install.sh --no-shell` — Skip changing the default login shell to `zsh`.

Existing non-symlink config files or directories are backed up with a timestamp (`*.bak.YYYYMMDD-HHMMSS`) before `install.sh` replaces them with `ln -sfn`.

### Symlink Targets

| Source in `~/dotfiles` | Target | Platform |
| --- | --- | --- |
| `nvim/` | `~/.config/nvim` | macOS + Linux |
| `ghostty/config` | `~/.config/ghostty/config` | macOS + Linux |
| `foot/foot.ini` | `~/.config/foot/foot.ini` | Linux/Wayland only |
| `tmux/.tmux.conf` | `~/.tmux.conf` | macOS + Linux |
| `zsh/.zshrc` | `~/.zshrc` | macOS + Linux |
| `zsh/.zprofile` | `~/.zprofile` | macOS + Linux |
| `zsh/.zshenv` | `~/.zshenv` | macOS + Linux |
| `starship/starship.toml` | `~/.config/starship.toml` | macOS + Linux |
| `git/.gitconfig` | `~/.gitconfig` | macOS + Linux |
| `git/.gitignore_global` | `~/.gitignore_global` | macOS + Linux |
| `karabiner/karabiner.json` | `~/.config/karabiner/karabiner.json` | macOS only |
| `aerospace/.aerospace.toml` | `~/.aerospace.toml` | macOS only |

## Platform Setup Notes

### macOS

`install.sh` installs Homebrew if missing, CLI packages (`zsh`, `git`, `git-lfs`, `curl`, `unzip`, `neovim`, `tmux`, `ripgrep`, `fd`, `fzf`, `eza`, `lazygit`, `starship`, `atuin`, `zsh-autosuggestions`, `zsh-syntax-highlighting`, `python3`, `node`; `tar` is built into macOS), and casks (`ghostty`, `karabiner-elements`, `aerospace`, `font-meslo-lg-nerd-font`, `font-jetbrains-mono-nerd-font`).

After linking, open **Karabiner-Elements** and **AeroSpace**, enable their background services / Accessibility / Input Monitoring permissions in System Settings, and confirm the `dev` profile is selected.

### Ubuntu / Debian

`install.sh` installs apt packages (`zsh`, `git`, `git-lfs`, `curl`, `tar`, `unzip`, `build-essential`, `tmux`, `ripgrep`, `fd-find`, `fzf`, `python3`, `python3-venv`, `python3-pip`, `python3-pytest`, `nodejs`, `npm`, `zsh-autosuggestions`, `zsh-syntax-highlighting`, plus `xclip`/`wl-clipboard` if a GUI session is active), symlinks `fdfind` to `~/.local/bin/fd`, installs **Neovim 0.12+** directly from official GitHub releases (instead of distro apt packages), installs `starship`, `atuin`, `eza`, and `lazygit`, and optionally installs **MesloLGS NF** into `~/.local/share/fonts` on Linux desktops.

**foot** is symlinked on Linux/Wayland only (`~/.config/foot/foot.ini`). It is **not** installed by `install.sh` — install it yourself (e.g. `sudo apt install foot` on Ubuntu/Debian) since it is a Wayland-native terminal and not available via Homebrew on macOS.

## Machine-Local Config & Secrets

Do not commit API keys or machine-specific secrets to this repository. Put shell secrets/overrides in `~/.zshrc.local` (for example `export TOKENHARBOR_API_KEY="..."`), which is untracked and sourced by `zsh/.zshrc` if readable, and put machine-specific Git overrides (work email, signing keys, credential helpers) in `~/.gitconfig.local`, included by `git/.gitconfig`.

## Single-Source Ghostty 16-Color Theme

Ghostty controls the color palette for **Ghostty, tmux, and Neovim** together via the 16-color ANSI palette:

- `ghostty/config` sets `theme = Aura`, `font-family = MesloLGS NF`, and `background-opacity = 0.90`.
- `tmux/.tmux.conf` uses `bg=default,fg=default` and ANSI palette names (`blue`, `cyan`, `brightblack`, etc.).
- `nvim/lua/config/options.lua` sets `opt.termguicolors = false` with `apply_ansi_theme()`, and `nvim/lua/plugins/ui.lua` configures transparent 16-color ANSI themes for `lualine` and `bufferline`.

Changing `theme = ...` in Ghostty (`Cmd+Shift+,` to reload) updates Ghostty, tmux, and Neovim together automatically.

If you run without a Nerd Font, set `vim.g.have_nerd_font = false` in [nvim/init.lua](nvim/init.lua).

## First Launch (Neovim)

1. Start `nvim` and let `lazy.nvim` install plugins (or pass `--sync-nvim` to `install.sh`).
2. `nvim-treesitter` (`main` branch) installs `tree-sitter-cli` via Mason if needed and builds parsers in the background (`:TSUpdate` updates them anytime).
3. Open a source file so Mason installs configured LSP servers, formatters, and linters (`:Mason` to inspect).
4. Use a debug key (`<leader>Db`) once so `mason-nvim-dap` installs `debugpy` / `codelldb`.
5. Run `:checkhealth` if anything looks off.

## Neovim Keymap Overview

Leader is `Space`. Run `:KeyMap [filter]` inside Neovim to browse active keymaps, or see [COMMANDS.md](COMMANDS.md) for the full shortcut sheet across Karabiner, Ghostty, tmux, shell, and Neovim.

| Key | Action |
| --- | --- |
| `<Esc>` | Clear search highlight |
| `<C-h/j/k/l>` | Move between windows |
| `<Tab>` / `<S-Tab>` / `<leader>bp` | Next / previous / pin buffer |
| `<leader>w` / `<leader>q` / `<leader>Q` | Save / quit / quit all |
| `<leader>bd` / `<leader>bo` / `<leader>bn` | Delete / delete others / new buffer |
| `<leader>sv` / `<leader>sh` / `<leader>sc` / `<leader>so` / `<leader>se` | Split vertical / horizontal / close / only / equalize |
| `<leader>e` | Toggle file tree |
| `<leader>ff` / `<leader>fg` / `<leader>fb` / `<leader>fr` / `<leader>fd` | Telescope files / grep / buffers / recent / diagnostics |
| `<leader>cf` / `<leader>rn` / `<leader>ca` | Format / rename / code action |
| `gd` / `gD` / `gR` / `gi` / `gt` / `K` | LSP navigation / hover |
| `<leader>d`, `[d` / `]d` | Line diagnostics / prev & next diagnostic |
| `<leader>gs` / `<leader>gp` / `<leader>gr` / `<leader>gS` / `<leader>gu` | Hunk stage / preview / reset / stage buffer / undo |
| `<leader>gb` / `<leader>gd` / `<leader>gD` / `<leader>gv` | Git blame / diff / diff last commit / Diffview |
| `<leader>tt` / `<leader>tf` / `<leader>tv` / `<leader>th` / `<leader>tg` | Built-in terminal (toggle/float/vert/horiz) / lazygit |
| `<leader>Db` / `<leader>Dc` / `<leader>Du` / `<leader>Di` / `<leader>Do` / `<leader>DO` / `<leader>Dr` | Debug breakpoint / continue / UI / step / REPL |
| `<leader>Tr` / `<leader>Tf` / `<leader>Ts` / `<leader>To` | Run test / file / summary / output |
| `<leader>ti` / `<leader>tI` | Toggle completion (buffer) / Intellisense (global) |

Treesitter text objects: `af`/`if` (function), `ac`/`ic` (class), `aa`/`ia` (parameter); `]f`/`[f` and `]c`/`[c` jump between functions/classes.
