# ~/.zprofile — loaded by login zsh shells

if [[ "$OSTYPE" == darwin* ]]; then
  # Homebrew (Apple Silicon or Intel)
  if [[ -x /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  elif [[ -x /usr/local/bin/brew ]]; then
    eval "$(/usr/local/bin/brew shellenv)"
  fi

  # macOS-only tools & SDKs
  [[ -d "/Applications/Obsidian.app/Contents/MacOS" ]] && path+=("/Applications/Obsidian.app/Contents/MacOS")
  [[ -d "$HOME/.lmstudio/bin" ]] && path+=("$HOME/.lmstudio/bin")

  if [[ -d "$HOME/Library/Android/sdk" ]]; then
    export ANDROID_HOME="$HOME/Library/Android/sdk"
    [[ -d "$ANDROID_HOME/platform-tools" ]] && path=("$ANDROID_HOME/platform-tools" $path)
    [[ -d "$ANDROID_HOME/emulator" ]] && path+=("$ANDROID_HOME/emulator")
    [[ -d "$ANDROID_HOME/build-tools/36.1.0" ]] && path+=("$ANDROID_HOME/build-tools/36.1.0")
  fi
elif [[ -x /home/linuxbrew/.linuxbrew/bin/brew ]]; then
  eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
fi

# Keep user-local binaries ahead of system paths after macOS path_helper
[[ -d "$HOME/.local/bin" ]] && path=("$HOME/.local/bin" $path)
