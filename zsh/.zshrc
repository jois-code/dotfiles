# ~/.zshrc — interactive zsh configuration (macOS + Ubuntu/Debian)

# Deduplicate PATH even when inherited from a parent environment
typeset -U path PATH

# Ensure Neovim is the default editor
export EDITOR="nvim"
export VISUAL="nvim"

# Disable terminal bell
unsetopt BEEP

# History
HISTFILE="${ZDOTDIR:-$HOME}/.zsh_history"
HISTSIZE=10000
SAVEHIST=10000
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_SAVE_NO_DUPS
setopt HIST_IGNORE_SPACE
setopt APPEND_HISTORY

# Keep Emacs line-editing keybindings (Alt+Left/Right word nav, Ctrl+A/E/W)
# even though EDITOR/VISUAL is set to nvim.
bindkey -e

# Portable Delete / Home / End / Up / Down bindings (needed on Linux; matches macOS /etc/zshrc)
zmodload -F zsh/terminfo +p:terminfo 2>/dev/null || true
[[ -n "${terminfo[kdch1]:-}" ]] && bindkey "${terminfo[kdch1]}" delete-char
[[ -n "${terminfo[khome]:-}" ]] && bindkey "${terminfo[khome]}" beginning-of-line
[[ -n "${terminfo[kend]:-}" ]] && bindkey "${terminfo[kend]}" end-of-line
[[ -n "${terminfo[kcuu1]:-}" ]] && bindkey "${terminfo[kcuu1]}" up-line-or-search
[[ -n "${terminfo[kcud1]:-}" ]] && bindkey "${terminfo[kcud1]}" down-line-or-search
# Fallback xterm-style Alt+Left / Alt+Right word navigation (Ghostty sends esc:b / esc:f)
bindkey '^[[1;3D' backward-word
bindkey '^[[1;3C' forward-word

# Cached completion initialization (rebuild dump at most once every 24 hours)
mkdir -p "$HOME/.zsh/cache"
autoload -Uz compinit
() {
  emulate -L zsh
  setopt extended_glob
  local zcompdump="$HOME/.zsh/cache/.zcompdump"
  if [[ -n "$zcompdump"(#qN.mh+24) || ! -f "$zcompdump" ]]; then
    compinit -d "$zcompdump"
  else
    compinit -C -d "$zcompdump"
  fi
}

# Completion styling
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
zstyle ':completion:*' menu select
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*:*:*:*:descriptions' format '%F{green}-- %d --%f'
zstyle ':completion:*:warnings' format '%F{red}-- no matches found --%f'
zstyle ':completion:*' list-suffixes
zstyle ':completion:*' expand prefix suffix
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "$HOME/.zsh/cache"

# Directory listing (eza -> macOS ls -G -> GNU ls --color)
if command -v eza >/dev/null 2>&1; then
  alias ls='eza --icons --group-directories-first'
  alias ll='eza --icons --group-directories-first -lh'
  alias la='eza --icons --group-directories-first -lha'
  alias lt='eza --icons --group-directories-first --tree --level=2'
elif [[ "$OSTYPE" == darwin* ]]; then
  export CLICOLOR=1
  export LSCOLORS=ExGxBxDxCxEgEdxbxgxcxd
  alias ls='ls -G'
  alias ll='ls -lhG'
  alias la='ls -lhaG'
else
  alias ls='ls --color=auto'
  alias ll='ls -lh --color=auto'
  alias la='ls -lha --color=auto'
fi

alias vim='nvim'

# macOS Obsidian vault shortcut (only when present)
if [[ "$OSTYPE" == darwin* && -d "$HOME/Documents/Obsidian/My Vault/1 - Daily Journal" ]]; then
  alias journal='cd "$HOME/Documents/Obsidian/My Vault/1 - Daily Journal"'
fi

# fzf default commands (supports fd or Debian/Ubuntu fdfind)
if command -v fd >/dev/null 2>&1; then
  _fd_bin="fd"
elif command -v fdfind >/dev/null 2>&1; then
  _fd_bin="fdfind"
fi

if [[ -n "${_fd_bin:-}" ]]; then
  export FZF_DEFAULT_COMMAND="$_fd_bin --type f --strip-cwd-prefix --hidden --follow \
    --exclude .git \
    --exclude .android \
    --exclude .antigravity \
    --exclude .antigravity-ide \
    --exclude .BurpSuite \
    --exclude .cache \
    --exclude .cocoapods \
    --exclude .cpan \
    --exclude .dart-tool \
    --exclude .dartServer \
    --exclude .docker \
    --exclude .flutter-devtools \
    --exclude .frida \
    --exclude .gemini \
    --exclude .Genymobile \
    --exclude .gradle \
    --exclude .homebrew \
    --exclude .keras \
    --exclude .local \
    --exclude .malfrats \
    --exclude .matplotlib \
    --exclude .mitmproxy \
    --exclude .npm \
    --exclude .objection \
    --exclude .openjfx \
    --exclude .pub-cache \
    --exclude .rustup \
    --exclude .securecoder \
    --exclude .skiko \
    --exclude .streamlit \
    --exclude .swiftpm \
    --exclude .vim_runtime \
    --exclude .vscode \
    --exclude venv \
    --exclude env \
    --exclude base_decoded \
    --exclude .next \
    --exclude pesu_splits \
    --exclude pesu_test \
    --exclude .config \
    --exclude Documents/Chemistry \
    --exclude .vscode-shared \
    --exclude .Trash \
    --exclude node_modules \
    --exclude AndroidStudioProjects \
    --exclude ApkProjects \
    --exclude rootAVD \
    --exclude Library \
    --exclude go \
    --exclude Movies \
    --exclude Music \
    --exclude Pictures"
  export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
  export FZF_ALT_C_COMMAND="$_fd_bin --type d --strip-cwd-prefix --hidden --follow \
    --exclude .git \
    --exclude .android \
    --exclude .cache \
    --exclude .gradle \
    --exclude .npm \
    --exclude .rustup \
    --exclude .pub-cache \
    --exclude node_modules \
    --exclude AndroidStudioProjects \
    --exclude Library"
  unset _fd_bin
fi

# Prompt & shell history tools
if [[ "${TERM:-}" != "dumb" ]] && command -v starship >/dev/null 2>&1; then
  eval "$(starship init zsh)"
fi

if command -v atuin >/dev/null 2>&1; then
  eval "$(atuin init zsh --disable-up-arrow)"
  # Keep Ctrl+R Atuin search, but avoid spawning `atuin search` on every keystroke
  ZSH_AUTOSUGGEST_STRATEGY=(history)
fi

# Zsh plugins (fast file-existence checks across Apple Silicon, Intel, and Ubuntu)
for _zsh_share in /opt/homebrew/share /usr/local/share /usr/share; do
  if [[ -r "$_zsh_share/zsh-autosuggestions/zsh-autosuggestions.zsh" ]]; then
    source "$_zsh_share/zsh-autosuggestions/zsh-autosuggestions.zsh"
    break
  fi
done

for _zsh_share in /opt/homebrew/share /usr/local/share /usr/share; do
  if [[ -r "$_zsh_share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]]; then
    source "$_zsh_share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
    break
  fi
done
unset _zsh_share

# Machine-local secrets and overrides (untracked)
[[ -r "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"

# Greeting on interactive TTY sessions
[[ -t 1 ]] && echo "Welcome Back Boss 😊"

# bun completions
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"
