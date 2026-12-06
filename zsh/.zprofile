# ~/.zprofile: runs once per login shell (= every new tab on macOS)
# Environment and PATH only. Nothing interactive here.

# Homebrew: sets PATH, MANPATH, HOMEBREW_PREFIX...
eval "$(/opt/homebrew/bin/brew shellenv zsh)"

# Personal scripts and tools (pipx, uv, etc. install here)
typeset -U path
path=(
  "$HOME/.local/share/mise/shims"   # mise, for non-interactive programs (VS Code, scripts)
  "$HOME/.local/bin"                # personal scripts and tools
  $path
)

export RIPGREP_CONFIG_PATH="$HOME/.config/ripgrep/config"

# VS Code's `code` command
_vscode="/Applications/Visual Studio Code.app/Contents/Resources/app/bin"
[[ -d $_vscode ]] && path+=("$_vscode")
unset _vscode

# Machine-specific environment, not in the repo (work variables, extra PATH entries)
[[ -r ~/.zprofile.local ]] && source ~/.zprofile.local