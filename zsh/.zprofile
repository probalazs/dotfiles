# ~/.zprofile: runs once per login shell (= every new tab on macOS)
# Environment and PATH only. Nothing interactive here.

# Homebrew: sets PATH, MANPATH, HOMEBREW_PREFIX...
eval "$(/opt/homebrew/bin/brew shellenv zsh)"

# Personal scripts and tools (pipx, uv, etc. install here)
typeset -U path
path=("$HOME/.local/bin" $path)

export RIPGREP_CONFIG_PATH="$HOME/.config/ripgrep/config"