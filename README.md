# Shell Cheat Sheet

## History shortcuts

With `HIST_VERIFY` on, every `!` expansion is shown first; press Enter again to run it.

| Type | What you get | Example |
| --- | --- | --- |
| `!!` | The whole previous command | `sudo !!` |
| `!$` | Last argument of the previous command | `mkdir foo` then `cd !$` |
| `!*` | All arguments of the previous command | `ls a b` then `rm !*` |
| `!git` | Most recent command starting with `git` | `!git` |
| `^old^new` | Previous command with `old` replaced by `new` | `^stagign^staging` |
| Alt+. | Insert last argument at the cursor; press again to go further back | Needs `macos-option-as-alt` |
| ↑ / ↓ | Step through history |  |
| Ctrl-R | Search history backwards (fzf version comes in Step 8) |  |
| `  command ` | Leading space: not saved to history | `  export TOKEN=... ` |

**Looking at history**

| Command | Shows |
| --- | --- |
| `fc -li -10` | Last 10 commands with date and time |
| `history -i` | Whole history with timestamps |
| `fc -l -D -10` | Last 10 with how long each took |
| `tail ~/.zsh_history` | The raw file: `: <unix time>:<seconds>;command` |

## Line editing (emacs keys)

Ctrl acts on characters or the line, Alt on words. Kill = cut into the kill ring; yank = paste. Alt+key is the same as Esc, then key.

**Moving**

| Key | Does |
| --- | --- |
| Ctrl-A / Ctrl-E | Start / end of line |
| Ctrl-F / Ctrl-B | One character forward / back |
| Alt-F / Alt-B | One word forward / back (also Option+→ / ←) |

**Cutting, pasting, deleting**

| Key | Does |
| --- | --- |
| Ctrl-K | Cut from cursor to end of line |
| Ctrl-U | Cut the whole line |
| Ctrl-W | Cut the word before the cursor (stops at `/`) |
| Alt-D | Cut the word after the cursor |
| Ctrl-Y | Paste the last cut |
| Alt-Y | After Ctrl-Y: cycle back through earlier cuts |
| Ctrl-D | Delete character under cursor; on an empty line, close the shell |

**Fixing text**

| Key | Does |
| --- | --- |
| Ctrl-T | Swap two characters (`sl` → `ls`) |
| Alt-T | Swap two words |
| Alt-U / Alt-L / Alt-C | UPPERCASE / lowercase / Capitalise next word |
| Ctrl-\_ | Undo |

**zsh extras**

| Key | Does |
| --- | --- |
| Alt-Q | Park the line, run something else, get it back at the next prompt |
| Alt-H | Man page for the command being typed |
| Ctrl-L | Clear screen, keep current line |
| Ctrl-G | Cancel the current action |
| Ctrl-X Ctrl-E | Edit the line in `$EDITOR` |

**Exploring bindings**

| Command | Shows |
| --- | --- |
| `bindkey '^K'` | What a key is bound to |
| `bindkey` | All bindings |
| `zle -la` | All widgets, bound or not |
| Ctrl-V, then a key | The bytes the terminal sends for that key |

Later, fzf takes over Ctrl-T (file picker) and Ctrl-R (history search).

## fzf

fzf filters any list of lines interactively and prints what you pick. These keys come from `source <(fzf --zsh)` in `.zshrc`.

**Shell shortcuts**

| Key | Does |
| --- | --- |
| Ctrl-R | Search history; Ctrl-R again toggles sort by match / by time |
| Ctrl-T | Pick files or folders, insert their paths at the cursor |
| Alt-C | Pick a folder and `cd` into it |
| `**` then Tab | fzf completion for the current command: `nvim **<Tab>`, `cd dir/**<Tab>`, `kill -9 **<Tab>` |

**Inside fzf**

| Key | Does |
| --- | --- |
| Typing | Filter |
| ↑ ↓ or Ctrl-K / Ctrl-J | Move |
| Tab | Mark several items (where allowed) |
| Enter | Accept |
| Esc or Ctrl-C | Cancel |

**Search syntax**

| Type | Matches |
| --- | --- |
| `zsh` | Fuzzy: z…s…h in order |
| `'zsh` | Exact substring |
| `^brew` | Starts with `brew` |
| `.zsh$` | Ends with `.zsh` |
| `!test` | Does not contain `test` |
| `git push` | Both terms (space = AND) |
| `ls \| ll` | Either term (OR) |

**Using fzf directly**

| Command | Does |
| --- | --- |
| `ls \| fzf` | Pick from any list |
| `nvim "$(fzf)"` | Open the file you pick |
| `fzf --zsh \| less` | Read the widgets and bindings fzf installs |

## Completion

Tab completion comes from `compinit`; grey suggestions come from zsh-autosuggestions. Matching is case-insensitive (`doc<Tab>` → `Documents`).

**Tab completion**

| Key | Does |
| --- | --- |
| Tab | Complete; press again to open the menu |
| Arrow keys | Move through the menu |
| Enter | Accept the highlighted match |
| Keep typing | Leave the menu with the current match |
| Ctrl-G | Cancel |
| `cd -<Tab>` | Pick from recently visited folders |
| `**<Tab>` | fzf completion (see fzf) |

**Autosuggestions (grey text)**

| Key | Does |
| --- | --- |
| → or Ctrl-E | Accept the whole suggestion |
| Option+→ or Alt-F | Accept one word |
| Keep typing | Narrow or dismiss it |
| Any edit, Ctrl-U | Ignore it; it is not part of the line until accepted |
