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
