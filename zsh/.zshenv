# ~/.zshenv — loaded by every zsh invocation (interactive and non-interactive)

# Deduplicate PATH entries automatically across all zsh startup files
typeset -U path PATH

# Default editors
export EDITOR="nvim"
export VISUAL="nvim"

# User-local binaries (Ubuntu fd symlink, starship, atuin, pip, antigravity, etc.)
[[ -d "$HOME/.local/bin" ]] && path=("$HOME/.local/bin" $path)

# Optional language/tool user bins (added only if present)
[[ -d "$HOME/Developer/flutter/bin" ]] && path=("$HOME/Developer/flutter/bin" $path)
[[ -d "$HOME/go/bin" ]] && path+=("$HOME/go/bin")
[[ -d "$HOME/.opencode/bin" ]] && path=("$HOME/.opencode/bin" $path)

# Homebrew on Linux — ensure brew is on PATH in every shell invocation.
# Login shells also run this via .zprofile; typeset -U keeps PATH deduplicated.
# Note: `brew shellenv` is a no-op here (it checks HOMEBREW_PATH, not PATH),
# so we add brew's bin/sbin directly.
if [[ "$OSTYPE" != darwin* && -d /home/linuxbrew/.linuxbrew/bin ]]; then
  path=("/home/linuxbrew/.linuxbrew/bin" "/home/linuxbrew/.linuxbrew/sbin" $path)
fi
[[ -r "$HOME/.cargo/env" ]] && . "$HOME/.cargo/env"
