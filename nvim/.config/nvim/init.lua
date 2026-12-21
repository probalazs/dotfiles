-- Line numbers: absolute on the cursor line, relative elsewhere
-- (relative makes counts like 5j / 3dk easy to read)
vim.o.number = true
vim.o.relativenumber = true

-- Always show the sign column so the text doesn't shift
-- when diagnostics or git signs appear later
vim.o.signcolumn = "yes"

-- Search: case-insensitive, unless you type an uppercase letter
vim.o.ignorecase = true
vim.o.smartcase = true

-- Persistent undo: undo history survives closing the file
vim.o.undofile = true

-- Open new splits right and below (feels natural, like Ghostty splits)
vim.o.splitright = true
vim.o.splitbelow = true

-- Keep 8 lines of context above and below the cursor
vim.o.scrolloff = 8

-- Indentation: 2 spaces (good default for C)
vim.o.expandtab = true
vim.o.shiftwidth = 2
vim.o.tabstop = 2

-- Show invisible characters that cause trouble: tabs, trailing spaces
vim.o.list = true
vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

-- Mouse in all modes (useful for resizing splits; ignore it otherwise)
vim.o.mouse = "a"

-- yank/paste go through the macOS clipboard
-- vim.o.clipboard = "unnamedplus"