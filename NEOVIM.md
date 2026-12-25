# Neovim cheat sheet

Dec 23, 2026 · @Balazs Prokics

## Editing grammar

Most commands are operator + target: `d` + `iw` = delete inner word. Leader is Space.

| Operators |  | Targets (text objects) |  |
| --- | --- | --- | --- |
| `d` / `c` / `y` | delete / change / yank | `iw` `ip` | word / paragraph |
| `v` | select | `i)` `i"` | inside brackets / quotes (works from before them too) |
| `gc` | comment (`gcc` = line) | `ia` / `aa` | argument / argument + comma |
| `gq` | format with clang-format | `iq` / `ib` | nearest quotes / nearest brackets |
| `>` / `<` | indent / dedent | `if` | arguments of a function call |
| `.` | repeat last change | `iN"` / `il"` | inside next / last quotes |

| Keys | What it does |
| --- | --- |
| `saiw"` / `sd"` / `sr"'` | surround: add / delete / replace |
| `van`, then `an` / `in` | grow / shrink selection (also `Alt-o` / `Alt-i`) |
| `J` / `K` (visual) | move selected lines down / up |
| `P` (visual) | paste over selection, keep the register |
| `<leader>y` / `<leader>p` | yank to / paste from macOS clipboard |
| `za` / `zM` / `zR` | toggle fold / close all / open all |

## Files, buffers and windows

For two files use `<C-^>`; for your main files use uppercase marks; for the rest type a few letters of the name.

| Keys | What it does |
| --- | --- |
| `<C-^>` | previous file and back |
| `mC` then `'C` | pin a file to mark C / jump to it (any capital letter) |
| `<leader><leader>` | `:b` + fuzzy name, `<Tab>`, `<CR>` |
| `<leader>b` / `<leader>f` / `<leader>o` | pick buffer / file / recent file (fzf) |
| `[b` / `]b` | previous / next buffer |
| `<C-o>` / `<C-i>` | jump back / forward through places |
| `-` | oil: open parent directory |
| `<C-h/j/k/l>` | move to window left / down / up / right |
| `<C-w>L` / `<C-w>J` | move window to far right / bottom |
| `<C-w>c` / `<C-w>o` / `<C-w>=` | close / only this / equal sizes |
| `<C-/>` | toggle terminal (remembers side and size) |
| `<Esc><Esc>` | leave terminal mode |

**Browsing folders (oil):** a folder is a buffer, so edit names like text and `:w` applies the changes to disk.

| Keys | What it does |
| --- | --- |
| `-` | open the current file’s folder; inside oil, go up one folder |
| `nvim .` / `:e .` / `_` | open the project root |
| `<CR>` | open file / enter folder |
| `<C-p>` / `g.` | preview file / show hidden files |
| `cw` / `dd` / `o` | rename / delete (to Trash) / create (`name/` = folder) |
| `dd` then `p` elsewhere | move a file |
| `:w` / `g?` | apply changes / all oil keys |

**In fzf pickers:** type to filter, `<CR>` open, `<C-v>` / `<C-s>` split, `<Tab>` multi-select, `<A-q>` to quickfix.

## Search, quickfix and build

Searches and build errors land in the quickfix list; step through it with `]q`.

| Keys | What it does |
| --- | --- |
| `<leader>g` / `<leader>*` | live grep / grep word under cursor (fzf) |
| `:grep pattern` | ripgrep into the quickfix list |
| `<leader>m` | build with CMake; errors go to quickfix |
| `]q` / `[q` | next / previous quickfix entry |
| `:copen` / `:cclose` | open / close the quickfix window |
| `:cdo s/old/new/g \| update` | replace in every match and save |
| `:colder` / `:cnewer` | earlier / later result lists |
| `<leader>r` | reopen the last fzf picker |
| `/word` then `n` / `N` | search in file, next / previous |

## Code: LSP, completion, diagnostics

LSP keys start with `gr`; diagnostic keys use `d`. Files format on save.

| Keys | What it does |
| --- | --- |
| `K` | hover docs (press twice to enter the popup) |
| `gd` / `<C-]>` | go to definition |
| `grr` / `gri` / `grt` | references / implementation / type definition |
| `grn` / `gra` | rename / code actions (fixes like a missing include) |
| `gO` / `<leader>s` / `<leader>S` | symbols: file / file (fzf) / project |
| `<C-s>` (insert) | function signature help |
| `<leader>cf` | format file now |
| `]d` / `[d` / `<C-w>d` | next / previous diagnostic / full message |
| `<leader>dd` / `<leader>dw` | diagnostics in file / project (fzf) |
| `<leader>dq` / `<leader>dl` | diagnostics to quickfix / toggle lines under code |

**Completion menu:** opens as you type. `<Tab>` / `<S-Tab>` move, `<CR>` accepts a selected item, `<C-e>` closes, `<Tab>` also jumps between snippet fields.

| Keys (insert mode) | Completes |
| --- | --- |
| `<C-Space>` | LSP items only |
| `<C-n>` | words from open buffers |
| `<C-x><C-f>` / `<C-x><C-l>` | file paths / whole lines |
| `<C-r>` + register | insert a register (`<C-r>+` = clipboard) |

## Git, debugging, undo and help

| Keys | What it does |
| --- | --- |
| `]h` / `[h` | next / previous git hunk |
| `<leader>hp` / `<leader>hs` / `<leader>hr` | preview / stage / reset hunk |
| `<leader>hb` | blame current line |
| `F5` / `F9` | start or continue debugging / toggle breakpoint |
| `F10` / `F11` / `F12` | step over / into / out (hold `fn` on a Mac keyboard) |
| `<leader>xs` / `<leader>xh` / `<leader>xr` | variables sidebar / value under cursor / debug REPL |
| `u` / `<C-r>` | undo / redo |
| `g-` / `g+` | back / forward in time, across undo branches |
| `:earlier 10m` / `:later 10m` | file as it was 10 minutes ago / forward again |
| `<leader>u` | undo tree window |
| `<leader>k` | search all keymaps by description |
| Pause after `<leader>`, `g`, `z`, `[`, `"` | hint window with what can follow |
| `:help topic` / `:checkhealth` | docs / setup check |

## Where things live in the config

`nvim/.config/nvim/init.lua` sets the leader key and loads these files from `lua/config/`, in this order:

| File | What is in it |
| --- | --- |
| `editor.lua` | options, colorscheme, general keymaps, mini.nvim, undo tree, Neovide |
| `navigation.lua` | `:find`, grep, build, quickfix, buffers, fzf, oil |
| `code.lua` | treesitter, completion, LSP keymaps, diagnostics, formatting |
| `languages.lua` | one language server setup per language |
| `tools.lua` | git signs, lazygit, terminal, debugger |

After adding a new file, run `stow nvim` in this repo to link it.
