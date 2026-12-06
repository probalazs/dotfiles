# ─── History ──────────────────────────────────────────────
HISTFILE=$HOME/.zsh_history
HISTSIZE=100000           # lines kept in memory
SAVEHIST=100000           # lines saved to the file

setopt EXTENDED_HISTORY       # record when each command ran and how long it took
setopt SHARE_HISTORY          # every tab writes immediately and sees the others' commands
setopt HIST_IGNORE_ALL_DUPS   # running a command again removes its older copy
setopt HIST_IGNORE_SPACE      # a command starting with a space is not saved
setopt HIST_REDUCE_BLANKS     # strip extra spaces before saving
setopt HIST_VERIFY            # !! and friends expand first; Enter again to run

# ─── Completion ───────────────────────────────────────────
autoload -Uz compinit
compinit

zstyle ':completion:*' menu select                              # arrow keys move through the matches
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'       # case-insensitive: doc<Tab> → Documents
zstyle ':completion:*' group-name ''                             # group matches by type
zstyle ':completion:*:descriptions' format '%F{yellow}-- %d --%f' # heading for each group
zstyle ':completion:*' list-colors ''                            # coloured file lists
zstyle ':completion:*' use-cache on                              # cache slow completions
zstyle ':completion:*' cache-path "$HOME/.cache/zsh/zcompcache"

# fzf-tab settings (read when the plugin loads)
zstyle ':fzf-tab:*' use-fzf-default-opts yes
zstyle ':fzf-tab:*' switch-group '<' '>'
zstyle ':completion:*:git-checkout:*' sort false
zstyle ':fzf-tab:complete:(cd|z):*' fzf-preview 'eza -1 --color=always $realpath'
zstyle ':fzf-tab:complete:(nvim|code|cat|bat|less):*' fzf-preview \
  'if [ -d $realpath ]; then eza -1 --color=always $realpath; else bat --color=always --style=numbers --line-range=:200 $realpath; fi

# ─── Key bindings ─────────────────────────────────────────
bindkey -e        # emacs-style keys. Set explicitly: if $EDITOR contains "vi", zsh switches to vi mode on its own

# ↑ / ↓ search history for what you've already typed: "git" + ↑ cycles through git commands only
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search

# Option + ← / →  move by word (needs macos-option-as-alt in Ghostty)
bindkey '^[[1;3D' backward-word
bindkey '^[[1;3C' forward-word

# Ctrl-X Ctrl-E: open the current command in your editor; save and close to put it back
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey '^X^E' edit-command-line

# Ctrl-W / Option-Backspace stop at "/", so they delete one path segment, not the whole path
WORDCHARS='*?_-.[]~=&;!#$%^(){}<>'

# ─── Directory navigation ─────────────────────────────────
setopt AUTO_CD             # type a folder name to cd into it: `..`, `Sources`
setopt AUTO_PUSHD          # every cd remembers where you came from
setopt PUSHD_IGNORE_DUPS   # ...without remembering the same folder twice
setopt PUSHD_SILENT        # ...and without printing the list each time
setopt INTERACTIVE_COMMENTS   # allow `# comments` on the command line, like in scripts

# ─── Aliases ──────────────────────────────────────────────
alias c='clear'           
alias ...='cd ../..'       # `..` is covered by AUTO_CD, but `...` isn't a real folder
alias reload='exec zsh'    # restart the shell after editing config
alias paths='print -l $path'
alias bcd='builtin cd'
alias bb="brew bundle"
alias se="starship explain"

# ─── Listing ──────────────────────────────────────────────
alias ls='ls -G'   # real BSD ls, with colours

if (( $+commands[eza] )); then
  alias l='eza --group-directories-first --icons=auto'
  alias ll='eza -la --git --header --group-directories-first --time-style=relative --icons=auto'
  alias lt='eza --tree --level=2 --git-ignore --icons=auto'
else
  alias ll='ls -lAh'
fi

# ─── fzf ──────────────────────────────────────────────────
if (( $+commands[fzf] )); then
  source <(fzf --zsh)
fi
export FZF_DEFAULT_OPTS='--height 40% --layout=reverse --border'

# ─── zoxide ───────────────────────────────────────────────
if (( $+commands[zoxide] )); then
  eval "$(zoxide init zsh --cmd cd)"
fi

# ─── zsh-autosuggestions ──────────────────────────────────
ZSH_AUTOSUGGEST_STRATEGY=(history completion)  # try history first, then Tab completion
ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=30             # no suggestions for long lines (e.g. pasted text)
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=8'         # colour 8 = grey in most themes

# ─── Starship prompt ──────────────────────────────────────
if (( $+commands[starship] )); then
  eval "$(starship init zsh)"
fi

# ─── zsh-syntax-highlighting ─────────────
ZSH_HIGHLIGHT_HIGHLIGHTERS=(main brackets)   # main = commands/args, brackets = matching pairs
ZSH_HIGHLIGHT_MAXLENGTH=512                  # skip highlighting very long lines (pastes)

# ─── bat ──────────────────────────────────────────────────
if (( $+commands[bat] )); then
  # fzf Ctrl-T: preview the selected file
  export FZF_CTRL_T_OPTS="--preview 'if [ -d {} ]; then eza --tree --level=2 --color=always {}; else bat --color=always --style=numbers --line-range=:300 {}; fi'"
  # man pages in colour, through bat
  export MANPAGER="sh -c 'col -bx | bat -l man -p'"
fi

# ─── fd (also feeds fzf) ──────────────────────────────────
if (( $+commands[fd] )); then
  export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
  export FZF_CTRL_T_COMMAND='fd --hidden --follow --exclude .git'
  export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'

  # Used by ** completion
  _fzf_compgen_path() { fd --hidden --follow --exclude .git . "$1" }
  _fzf_compgen_dir()  { fd --type d --hidden --follow --exclude .git . "$1" }
fi

# rgf pattern: search with ripgrep, pick a match in fzf, open it in VS Code at that line
rgf() {
  local hit file rest line
  hit=$(rg --line-number --no-heading --color=always "$@" |
        fzf --ansi --delimiter : \
            --preview 'bat --color=always --highlight-line {2} {1}' \
            --preview-window '+{2}-10') || return
  file=${hit%%:*}
  rest=${hit#*:}
  line=${rest%%:*}
  code -g "$file:$line"
}

# ─── mise ─────────────────────────────────────────────────
if (( $+commands[mise] )); then
  eval "$(mise activate zsh)"
fi

# ─── Plugins via antidote (MUST stay last) ────────────────
source $HOMEBREW_PREFIX/opt/antidote/share/antidote/antidote.zsh
antidote load

# needs the plugin loaded: the styles array is created by syntax-highlighting
ZSH_HIGHLIGHT_STYLES[comment]='fg=8'