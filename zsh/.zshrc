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