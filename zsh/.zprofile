# ~/.zprofile: runs once per login shell (= every new tab on macOS)
# Environment and PATH only. Nothing interactive here.

# Homebrew: sets PATH, MANPATH, HOMEBREW_PREFIX...
eval "$(/opt/homebrew/bin/brew shellenv zsh)"

# Personal scripts and tools (pipx, uv, etc. install here)
typeset -U path
path=("$HOME/.local/bin" $path)

export RIPGREP_CONFIG_PATH="$HOME/.config/ripgrep/config"

# VS Code's `code` command
_vscode="/Applications/Visual Studio Code.app/Contents/Resources/app/bin"
[[ -d $_vscode ]] && path+=("$_vscode")
unset _vscode