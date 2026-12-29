-- How editing feels: options, general keymaps, small editing plugins

local map = vim.keymap.set
local group = vim.api.nvim_create_augroup("user_editor", { clear = true })

-- Options ---------------------------------------------------------------------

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

-- colorscheme
vim.o.background = "dark"
vim.cmd.colorscheme("retrobox")

-- Keymaps ---------------------------------------------------------------------

-- Update plugins
map("n", "<leader>pu", function() vim.pack.update() end, { desc = "Update plugins" })

-- Esc in normal mode also clears search highlighting
map("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })

-- System clipboard on demand (useful if you left 'clipboard' off in Step 1)
map({ "n", "v" }, "<leader>y", [["+y]], { desc = "Yank to system clipboard" })
map("n", "<leader>Y", [["+Y]], { desc = "Yank line to system clipboard" })
map({ "n", "v" }, "<leader>p", [["+p]], { desc = "Paste from system clipboard" })

-- Move selected lines up/down in visual mode, re-indenting as they move
map("v", "J", ":m '>+1<CR>gv=gv", { desc = "Move selection down" })
map("v", "K", ":m '<-2<CR>gv=gv", { desc = "Move selection up" })

-- Move between windows
map("n", "<C-h>", "<C-w>h", { desc = "Window left" })
map("n", "<C-j>", "<C-w>j", { desc = "Window down" })
map("n", "<C-k>", "<C-w>k", { desc = "Window up" })
map("n", "<C-l>", "<C-w>l", { desc = "Window right" })

-- Autocommands ----------------------------------------------------------------

-- Reload files changed outside Neovim (e.g. by Claude Code or git)
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter" }, {
  group = group,
  desc = "Check for external file changes",
  command = "checktime",
})
-- Briefly highlight text after yanking, so you see what got copied
vim.api.nvim_create_autocmd("TextYankPost", {
  group = group,
  desc = "Highlight yanked text",
  callback = function()
    vim.hl.hl_op()
  end,
})

-- Reopen files where you left the cursor last time
vim.api.nvim_create_autocmd("BufReadPost", {
  group = group,
  desc = "Restore last cursor position",
  callback = function(args)
    -- Commit messages should always start at the top
    if vim.bo[args.buf].filetype == "gitcommit" then
      return
    end
    local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
    local line_count = vim.api.nvim_buf_line_count(args.buf)
    if mark[1] > 0 and mark[1] <= line_count then
      vim.api.nvim_win_set_cursor(0, mark)
    end
  end,
})

-- Surround, pairs, text objects, key hints (mini.nvim) ------------------------

vim.pack.add({
  "https://github.com/nvim-mini/mini.nvim",
})

-- keymap hints
local miniclue = require("mini.clue")
miniclue.setup({
  triggers = {
    { mode = "n", keys = "<Leader>" },
    { mode = "x", keys = "<Leader>" },
    { mode = "n", keys = "g" },
    { mode = "x", keys = "g" },
    { mode = "n", keys = "[" },
    { mode = "n", keys = "]" },
    { mode = "n", keys = "z" },
    { mode = "x", keys = "z" },
    { mode = "n", keys = "<C-w>" },
    { mode = "n", keys = "'" },
    { mode = "n", keys = "`" },
    { mode = "n", keys = '"' },
    { mode = "x", keys = '"' },
    { mode = "i", keys = "<C-r>" },
  },
  clues = {
    -- Descriptions for Vim's built-in keys
    miniclue.gen_clues.g(),
    miniclue.gen_clues.z(),
    miniclue.gen_clues.windows(),
    miniclue.gen_clues.marks(),
    miniclue.gen_clues.registers(),
    -- Names for your own key groups
    { mode = "n", keys = "<Leader>c", desc = "+Code" },
    { mode = "n", keys = "<Leader>d", desc = "+Diagnostics" },
    { mode = "n", keys = "<Leader>h", desc = "+Git hunks" },
    { mode = "n", keys = "<Leader>x", desc = "+Debug" },
  },
  window = { delay = 300 },
})

require("mini.surround").setup()
require("mini.pairs").setup()
require("mini.ai").setup({
  mappings = {
    -- Keep Neovim's built-in an/in for incremental selection;
    -- use aN/iN for "next" text objects instead
    around_next = "aN",
    inside_next = "iN",
  },
})

-- Undo tree and indentation ---------------------------------------------------

-- Undo tree (built in since 0.12)
vim.cmd.packadd("nvim.undotree")
map("n", "<leader>u", "<cmd>Undotree<CR>", { desc = "Undo tree" })

-- Detect indentation from file content
vim.pack.add({
  "https://github.com/NMAC427/guess-indent.nvim",
})
require("guess-indent").setup({})

-- Neovide ---------------------------------------------------------------------

-- Neovide (GUI) settings; ignored in terminal Neovim
if vim.g.neovide then
  vim.o.guifont = "JetBrainsMono Nerd Font:h14"
  vim.g.neovide_input_macos_option_key_is_meta = "only_left" -- left Option = Alt
  vim.g.neovide_theme = "dark"
  -- No animations
  vim.g.neovide_cursor_animation_length = 0
  vim.g.neovide_cursor_short_animation_length = 0
  vim.g.neovide_cursor_trail_size = 0
  vim.g.neovide_scroll_animation_length = 0
  vim.g.neovide_position_animation_length = 0
  vim.g.neovide_cursor_vfx_mode = ""

  -- Cmd-based shortcuts, like a normal Mac app
  map({ "n", "v" }, "<D-c>", [["+y]], { desc = "Copy" })
  map({ "n", "v" }, "<D-v>", [["+p]], { desc = "Paste" })
  map("i", "<D-v>", "<C-r>+", { desc = "Paste" })
  map("n", "<D-s>", "<cmd>write<CR>", { desc = "Save" })
end
