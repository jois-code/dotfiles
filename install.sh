#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TIMESTAMP="$(date +%Y%m%d-%H%M%S)"

LINKS_ONLY=false
SKIP_SHELL=false
SYNC_NVIM="auto"

usage() {
  cat <<'EOF'
Usage: ./install.sh [OPTIONS]

Cross-platform bootstrap and symlink installer for macOS and Ubuntu/Debian.

Options:
  --links-only     Only create symlinks (skip package installation, shell change, and Lazy sync)
  --no-shell       Skip prompting/changing the default login shell to zsh
  --sync-nvim      Run `nvim --headless "+Lazy! sync" +qa` after linking
  --no-sync-nvim   Skip `nvim --headless "+Lazy! sync" +qa`
  -h, --help       Show this help message
EOF
}

log()  { printf '[info] %s\n' "$*"; }
warn() { printf '[warn] %s\n' "$*" >&2; }
die()  { printf '[err]  %s\n' "$*" >&2; exit 1; }

while (($# > 0)); do
  case "$1" in
    --links-only)   LINKS_ONLY=true ;;
    --no-shell)     SKIP_SHELL=true ;;
    --sync-nvim)    SYNC_NVIM="yes" ;;
    --no-sync-nvim) SYNC_NVIM="no" ;;
    -h|--help)      usage; exit 0 ;;
    *)              usage >&2; die "Unknown option: $1" ;;
  esac
  shift
done

detect_platform() {
  case "$(uname -s)" in
    Darwin)
      PLATFORM="macos"
      ;;
    Linux)
      if [[ -r /etc/os-release ]] && command -v apt-get >/dev/null 2>&1; then
        # shellcheck disable=SC1091
        . /etc/os-release
        if [[ "${ID:-}" == "ubuntu" || "${ID:-}" == "debian" || "${ID_LIKE:-}" == *debian* || "${ID_LIKE:-}" == *ubuntu* ]]; then
          PLATFORM="debian"
          return 0
        fi
      fi
      die "Unsupported Linux distribution (only Ubuntu/Debian with apt-get is supported)."
      ;;
    *)
      die "Unsupported OS: $(uname -s)"
      ;;
  esac
}

ensure_brew_in_path() {
  if command -v brew >/dev/null 2>&1; then
    return 0
  fi
  if [[ -x /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  elif [[ -x /usr/local/bin/brew ]]; then
    eval "$(/usr/local/bin/brew shellenv)"
  fi
}

install_macos_packages() {
  if [[ $EUID -eq 0 ]]; then
    die "Do not run install.sh as root on macOS."
  fi

  ensure_brew_in_path
  if ! command -v brew >/dev/null 2>&1; then
    log "Installing Homebrew..."
    NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    ensure_brew_in_path
  fi
  command -v brew >/dev/null 2>&1 || die "Homebrew installation failed or brew not found in PATH."

  # Note: tar is provided natively by macOS (/usr/bin/tar).
  local formulae=(
    zsh
    git
    git-lfs
    curl
    unzip
    neovim
    tmux
    ripgrep
    fd
    fzf
    eza
    lazygit
    starship
    atuin
    zsh-autosuggestions
    zsh-syntax-highlighting
    python3
    node
  )

  local missing_formulae=()
  local pkg
  for pkg in "${formulae[@]}"; do
    if ! brew list --formula "$pkg" >/dev/null 2>&1; then
      missing_formulae+=("$pkg")
    fi
  done

  if ((${#missing_formulae[@]} > 0)); then
    log "Installing Homebrew CLI tools: ${missing_formulae[*]}"
    brew install "${missing_formulae[@]}"
  else
    log "All Homebrew CLI tools already installed."
  fi

  local missing_casks=()
  if ! brew list --cask ghostty >/dev/null 2>&1 && [[ ! -d /Applications/Ghostty.app ]]; then
    missing_casks+=(ghostty)
  fi
  if ! brew list --cask karabiner-elements >/dev/null 2>&1 && [[ ! -d /Applications/Karabiner-Elements.app ]]; then
    missing_casks+=(karabiner-elements)
  fi
  if ! brew list --cask aerospace >/dev/null 2>&1 && [[ ! -d /Applications/AeroSpace.app ]]; then
    missing_casks+=(aerospace)
  fi
  if ! brew list --cask font-meslo-lg-nerd-font >/dev/null 2>&1 &&
     ! compgen -G "$HOME/Library/Fonts/*Meslo*" >/dev/null 2>&1 &&
     ! compgen -G "/Library/Fonts/*Meslo*" >/dev/null 2>&1; then
    missing_casks+=(font-meslo-lg-nerd-font)
  fi
  if ! brew list --cask font-jetbrains-mono-nerd-font >/dev/null 2>&1 &&
     ! compgen -G "$HOME/Library/Fonts/*JetBrains*" >/dev/null 2>&1 &&
     ! compgen -G "/Library/Fonts/*JetBrains*" >/dev/null 2>&1; then
    missing_casks+=(font-jetbrains-mono-nerd-font)
  fi

  if ((${#missing_casks[@]} > 0)); then
    log "Installing Homebrew casks: ${missing_casks[*]}"
    brew install --cask "${missing_casks[@]}"
  else
    log "All Homebrew casks already installed."
  fi
}

github_latest_tag() {
  local repo="$1"
  local effective_url
  effective_url="$(curl -fsSL -o /dev/null -w '%{url_effective}' "https://github.com/${repo}/releases/latest")"
  printf '%s\n' "${effective_url##*/}"
}

nvim_ver_ge_012() {
  command -v nvim >/dev/null 2>&1 || return 1
  local ver major minor
  ver="$(nvim --version | head -n1 | sed -nE 's/^NVIM v([0-9]+)\.([0-9]+).*/\1.\2/p')"
  [[ -n "$ver" ]] || return 1
  major="${ver%%.*}"
  minor="${ver#*.}"
  (( major > 0 || (major == 0 && minor >= 12) ))
}

install_neovim_ubuntu() {
  if nvim_ver_ge_012; then
    log "Neovim $(nvim --version | head -n1) already satisfies >= 0.12."
    return 0
  fi

  local arch nvim_arch tmpdir url
  arch="$(uname -m)"
  case "$arch" in
    x86_64|amd64)  nvim_arch="x86_64" ;;
    aarch64|arm64) nvim_arch="arm64" ;;
    *)             die "Unsupported architecture for Neovim release: $arch" ;;
  esac

  tmpdir="$(mktemp -d)"
  url="https://github.com/neovim/neovim/releases/latest/download/nvim-linux-${nvim_arch}.tar.gz"
  log "Installing Neovim 0.12+ from official GitHub release ($url)..."
  curl -fsSL "$url" -o "$tmpdir/nvim.tar.gz"
  $SUDO rm -rf /opt/nvim
  $SUDO mkdir -p /opt/nvim
  $SUDO tar -C /opt/nvim --strip-components=1 -xzf "$tmpdir/nvim.tar.gz"
  $SUDO ln -sfn /opt/nvim/bin/nvim /usr/local/bin/nvim
  rm -rf "$tmpdir"
}

install_starship_ubuntu() {
  if command -v starship >/dev/null 2>&1; then
    log "starship already installed."
    return 0
  fi
  log "Installing starship..."
  mkdir -p "$HOME/.local/bin"
  curl -fsSL https://starship.rs/install.sh | sh -s -- -y -b "$HOME/.local/bin"
}

install_atuin_ubuntu() {
  if command -v atuin >/dev/null 2>&1; then
    log "atuin already installed."
    return 0
  fi

  local arch atuin_arch tmpdir bin_path
  arch="$(uname -m)"
  case "$arch" in
    x86_64|amd64)  atuin_arch="x86_64" ;;
    aarch64|arm64) atuin_arch="aarch64" ;;
    *)             die "Unsupported architecture for atuin release: $arch" ;;
  esac

  tmpdir="$(mktemp -d)"
  log "Installing atuin from official GitHub release..."
  curl -fsSL "https://github.com/atuinsh/atuin/releases/latest/download/atuin-${atuin_arch}-unknown-linux-gnu.tar.gz" \
    -o "$tmpdir/atuin.tar.gz"
  tar -C "$tmpdir" -xzf "$tmpdir/atuin.tar.gz"
  bin_path="$(find "$tmpdir" -type f -name atuin | head -n1)"
  [[ -n "$bin_path" ]] || { rm -rf "$tmpdir"; die "Failed to locate atuin binary in release archive."; }
  mkdir -p "$HOME/.local/bin"
  install -m 0755 "$bin_path" "$HOME/.local/bin/atuin"
  rm -rf "$tmpdir"
}

install_eza_ubuntu() {
  if command -v eza >/dev/null 2>&1; then
    log "eza already installed."
    return 0
  fi

  log "Installing eza via official Debian/Ubuntu repository..."
  $SUDO mkdir -p /etc/apt/keyrings
  curl -fsSL https://raw.githubusercontent.com/eza-community/eza/main/deb.asc \
    | $SUDO gpg --dearmor --yes -o /etc/apt/keyrings/gierens.gpg
  echo "deb [signed-by=/etc/apt/keyrings/gierens.gpg] http://deb.gierens.de stable main" \
    | $SUDO tee /etc/apt/sources.list.d/gierens.list >/dev/null
  $SUDO chmod 644 /etc/apt/keyrings/gierens.gpg /etc/apt/sources.list.d/gierens.list
  $SUDO apt-get update
  $SUDO apt-get install -y eza
}

install_lazygit_ubuntu() {
  if command -v lazygit >/dev/null 2>&1; then
    log "lazygit already installed."
    return 0
  fi

  local arch lg_arch tag version tmpdir
  arch="$(uname -m)"
  case "$arch" in
    x86_64|amd64)  lg_arch="x86_64" ;;
    aarch64|arm64) lg_arch="arm64" ;;
    *)             die "Unsupported architecture for lazygit release: $arch" ;;
  esac

  tag="$(github_latest_tag jesseduffield/lazygit)"
  version="${tag#v}"
  [[ -n "$version" ]] || die "Failed to determine latest lazygit version."

  tmpdir="$(mktemp -d)"
  log "Installing lazygit ${tag} from GitHub release..."
  curl -fsSL "https://github.com/jesseduffield/lazygit/releases/download/${tag}/lazygit_${version}_Linux_${lg_arch}.tar.gz" \
    -o "$tmpdir/lazygit.tar.gz"
  tar -C "$tmpdir" -xzf "$tmpdir/lazygit.tar.gz" lazygit
  mkdir -p "$HOME/.local/bin"
  install -m 0755 "$tmpdir/lazygit" "$HOME/.local/bin/lazygit"
  rm -rf "$tmpdir"
}

install_nerd_font_linux() {
  if [[ -z "${DISPLAY:-}" && -z "${WAYLAND_DISPLAY:-}" && -z "${XDG_CURRENT_DESKTOP:-}" ]]; then
    return 0
  fi
  if find "$HOME/.local/share/fonts" -iname '*Meslo*' 2>/dev/null | grep -q .; then
    log "MesloLGS NF Nerd Font already present."
    return 0
  fi

  local tmpdir
  tmpdir="$(mktemp -d)"
  log "Installing MesloLGS NF Nerd Font into ~/.local/share/fonts..."
  curl -fsSL "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/Meslo.zip" -o "$tmpdir/Meslo.zip"
  mkdir -p "$HOME/.local/share/fonts/MesloLGSNF"
  unzip -qo "$tmpdir/Meslo.zip" '*.ttf' -d "$HOME/.local/share/fonts/MesloLGSNF"
  rm -rf "$tmpdir"
  if command -v fc-cache >/dev/null 2>&1; then
    fc-cache -f "$HOME/.local/share/fonts"
  fi
}

install_ubuntu_packages() {
  if [[ $EUID -eq 0 ]]; then
    SUDO=""
  elif command -v sudo >/dev/null 2>&1; then
    SUDO="sudo"
  else
    die "sudo is required to install packages on Ubuntu/Debian."
  fi

  local apt_pkgs=(
    zsh
    git
    git-lfs
    curl
    tar
    unzip
    build-essential
    tmux
    ripgrep
    fd-find
    fzf
    python3
    python3-venv
    python3-pip
    python3-pytest
    nodejs
    npm
    zsh-autosuggestions
    zsh-syntax-highlighting
    ca-certificates
    gnupg
    fontconfig
  )

  if [[ -n "${WAYLAND_DISPLAY:-}" ]]; then
    apt_pkgs+=(wl-clipboard)
  fi
  if [[ -n "${DISPLAY:-}" ]]; then
    apt_pkgs+=(xclip)
  fi
  if [[ -n "${XDG_CURRENT_DESKTOP:-}" && -z "${DISPLAY:-}" && -z "${WAYLAND_DISPLAY:-}" ]]; then
    apt_pkgs+=(xclip wl-clipboard)
  fi

  log "Installing apt packages..."
  $SUDO apt-get update
  $SUDO apt-get install -y "${apt_pkgs[@]}"

  mkdir -p "$HOME/.local/bin"
  export PATH="$HOME/.local/bin:$PATH"

  if command -v fdfind >/dev/null 2>&1 && ! command -v fd >/dev/null 2>&1; then
    ln -sfn "$(command -v fdfind)" "$HOME/.local/bin/fd"
    log "Linked ~/.local/bin/fd -> $(command -v fdfind)"
  fi

  install_neovim_ubuntu
  install_starship_ubuntu
  install_atuin_ubuntu
  install_eza_ubuntu
  install_lazygit_ubuntu
  install_nerd_font_linux
}

link_file() {
  local src="$1"
  local dst="$2"

  [[ -e "$src" ]] || die "Source path does not exist: $src"
  mkdir -p "$(dirname "$dst")"

  if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
    log "Already linked: $dst -> $src"
    return 0
  fi

  if [[ -e "$dst" && ! -L "$dst" ]]; then
    local backup="${dst}.bak.${TIMESTAMP}"
    mv "$dst" "$backup"
    log "Backed up existing $dst -> $backup"
  fi

  ln -sfn "$src" "$dst"
  log "Linked: $dst -> $src"
}

create_symlinks() {
  link_file "$DOTFILES_DIR/nvim"                 "$HOME/.config/nvim"
  link_file "$DOTFILES_DIR/ghostty/config"       "$HOME/.config/ghostty/config"
  # foot is a Wayland terminal (Linux only); Ghostty remains the macOS terminal.
  if [[ "$PLATFORM" != "macos" ]]; then
    link_file "$DOTFILES_DIR/foot/foot.ini"      "$HOME/.config/foot/foot.ini"
  fi
  link_file "$DOTFILES_DIR/tmux/.tmux.conf"      "$HOME/.tmux.conf"
  link_file "$DOTFILES_DIR/zsh/.zshrc"           "$HOME/.zshrc"
  link_file "$DOTFILES_DIR/zsh/.zprofile"        "$HOME/.zprofile"
  link_file "$DOTFILES_DIR/zsh/.zshenv"          "$HOME/.zshenv"
  link_file "$DOTFILES_DIR/starship/starship.toml" "$HOME/.config/starship.toml"
  link_file "$DOTFILES_DIR/git/.gitconfig"         "$HOME/.gitconfig"
  link_file "$DOTFILES_DIR/git/.gitignore_global"  "$HOME/.gitignore_global"

  if [[ "$PLATFORM" == "macos" ]]; then
    link_file "$DOTFILES_DIR/karabiner/karabiner.json" "$HOME/.config/karabiner/karabiner.json"
    link_file "$DOTFILES_DIR/aerospace/.aerospace.toml" "$HOME/.aerospace.toml"
  fi
}

current_login_shell() {
  if [[ "$PLATFORM" == "macos" ]]; then
    dscl . -read "/Users/$USER" UserShell 2>/dev/null | awk '{print $2}' || printf '%s\n' "${SHELL:-}"
  else
    getent passwd "$USER" 2>/dev/null | cut -d: -f7 || printf '%s\n' "${SHELL:-}"
  fi
}

maybe_set_default_shell() {
  [[ "$LINKS_ONLY" == false && "$SKIP_SHELL" == false ]] || return 0

  local zsh_bin current_shell answer
  zsh_bin="$(command -v zsh || true)"
  [[ -n "$zsh_bin" ]] || { warn "zsh not found; skipping default shell check."; return 0; }

  current_shell="$(current_login_shell)"
  if [[ "$current_shell" == */zsh ]]; then
    log "Default login shell is already zsh ($current_shell)."
    return 0
  fi

  if [[ ! -t 0 ]]; then
    log "Non-interactive session: run 'chsh -s $zsh_bin' to set zsh as your default login shell."
    return 0
  fi

  printf 'Set %s as your default login shell? [y/N] ' "$zsh_bin"
  read -r answer
  case "$answer" in
    [yY]|[yY][eE][sS])
      if ! grep -qxF "$zsh_bin" /etc/shells 2>/dev/null; then
        log "Adding $zsh_bin to /etc/shells..."
        if [[ $EUID -eq 0 ]]; then
          printf '%s\n' "$zsh_bin" >> /etc/shells
        else
          printf '%s\n' "$zsh_bin" | sudo tee -a /etc/shells >/dev/null
        fi
      fi
      chsh -s "$zsh_bin" || warn "Could not change default shell automatically; run: chsh -s $zsh_bin"
      ;;
    *)
      log "Skipped changing default shell."
      ;;
  esac
}

maybe_sync_nvim() {
  if [[ "$SYNC_NVIM" == "no" ]]; then
    return 0
  fi
  if [[ "$LINKS_ONLY" == true && "$SYNC_NVIM" != "yes" ]]; then
    return 0
  fi
  command -v nvim >/dev/null 2>&1 || return 0
  command -v git >/dev/null 2>&1 || return 0

  if [[ "$SYNC_NVIM" == "auto" ]]; then
    if [[ ! -t 0 ]]; then
      log "Skipping headless Lazy sync in non-interactive mode (pass --sync-nvim to force)."
      return 0
    fi
    local answer
    printf 'Run headless Neovim plugin sync now (`nvim --headless "+Lazy! sync" +qa`)? [Y/n] '
    read -r answer
    case "$answer" in
      [nN]|[nN][oO])
        log "Skipped headless Neovim plugin sync."
        return 0
        ;;
    esac
  fi

  log "Syncing Neovim plugins via lazy.nvim..."
  if ! (
    cd "$HOME"
    NVIM_LOG_FILE="${TMPDIR:-/tmp}/nvim-dotfiles-sync.log" nvim --headless "+Lazy! sync" +qa
  ); then
    warn "Neovim Lazy sync returned non-zero; run 'nvim' interactively to finish setup."
  fi
  rm -f "$DOTFILES_DIR/nvim.log" "$DOTFILES_DIR/nvim/nvim.log"
}

print_next_steps() {
  printf '\n'
  log "Done! Next steps:"
  printf '  1. Put secrets and machine-local overrides in ~/.zshrc.local and ~/.gitconfig.local\n'
  printf '  2. Start a fresh login shell: exec zsh -l\n'
  printf '  3. Reload tmux (inside tmux: Caps+g then r, or: tmux source-file ~/.tmux.conf)\n'
  printf '  4. Reload or restart Ghostty (macOS: Cmd+Shift+,)\n'
  if [[ "$PLATFORM" == "macos" ]]; then
    printf '  5. Open Karabiner-Elements and AeroSpace, allow Accessibility/Input Monitoring in System Settings,\n'
    printf '     and verify Karabiner "dev" profile is active (Caps Lock -> tap Esc / hold Ctrl)\n'
  fi
  printf '  6. Launch nvim so Mason finishes installing LSP servers, formatters, and linters (:checkhealth)\n'
}

main() {
  detect_platform
  log "Detected platform: $PLATFORM"

  if [[ "$LINKS_ONLY" == false ]]; then
    if [[ "$PLATFORM" == "macos" ]]; then
      install_macos_packages
    else
      install_ubuntu_packages
    fi
  else
    log "--links-only set: skipping package installation."
  fi

  create_symlinks
  maybe_set_default_shell
  maybe_sync_nvim
  print_next_steps
}

main "$@"
