-- Finding and opening things: :find, grep, quickfix, fzf, file explorer

local map = vim.keymap.set
local group = vim.api.nvim_create_augroup("user_navigation", { clear = true })

-- Find and buffers ------------------------------------------------------------

-- :find uses fd for the file list, then fuzzy-matches what you typed
function _G.fd_find(arg, _)
  local files = vim.fn.systemlist({ "fd", "--type", "f", "--hidden", "--exclude", ".git" })
  if arg == "" then
    return files
  end
  return vim.fn.matchfuzzy(files, arg)
end

vim.o.findfunc = "v:lua.fd_find"

-- Fuzzy matching in command-line completion (:b, :e, :help ...)
vim.opt.wildoptions:append("fuzzy")

map("n", "<leader>bd", ":bd<CR>", { desc = "Delete buffer" })
map("n", "<leader>bl", ":ls<CR>", { desc = "List buffer" })

-- Grep, build, quickfix -------------------------------------------------------

-- ripgrep: vimgrep output format, smart case, include dotfiles, respect .gitignore
vim.o.grepprg = "rg --vimgrep --smart-case --hidden --glob=!.git"

-- Build with CMake; compiler errors go into the quickfix list
vim.o.makeprg = "cmake --build build"

-- After :grep or :make, open the quickfix window if there are results
vim.api.nvim_create_autocmd("QuickFixCmdPost", {
  group = group,
  pattern = { "grep", "make" },
  desc = "Open quickfix after grep/make",
  command = "cwindow",
})

map("n", "<leader>m", "<cmd>silent make<CR>", { desc = "Build (make)" })

-- Fuzzy finder (fzf-lua) ------------------------------------------------------

vim.pack.add({
  "https://github.com/ibhagwan/fzf-lua",
})

local fzf = require("fzf-lua")
fzf.setup({
  grep = {
    -- fzf-lua's default rg options, plus --hidden (but never inside .git)
    rg_opts = "--hidden --glob=!.git --column --line-number --no-heading"
        .. " --color=always --smart-case --max-columns=4096 -e",
  },
})
fzf.register_ui_select() -- use fzf for any "pick one" menu (e.g. LSP code actions later)

map("n", "<leader><leader>", function()
  fzf.buffers({
    previewer = false,
    winopts = { height = 0.4, width = 0.5 },
  })
end, { desc = "Buffers" })
map("n", "<leader>f", fzf.files, { desc = "Find files" })
map("n", "<leader>b", fzf.buffers, { desc = "Buffers" })
map("n", "<leader>g", fzf.live_grep, { desc = "Live grep" })
map("n", "<leader>*", fzf.grep_cword, { desc = "Grep word under cursor" })
map("n", "<leader>o", fzf.oldfiles, { desc = "Recent files" })
map("n", "<leader>h", fzf.help_tags, { desc = "Search help" })
map("n", "<leader>k", fzf.keymaps, { desc = "Search keymaps" })
map("n", "<leader>r", fzf.resume, { desc = "Resume last picker" })

-- File explorer (sidebar) ---------------------------------------------------------

-- File tree (sidebar)
vim.pack.add({
  "https://github.com/nvim-tree/nvim-tree.lua",
})

require("nvim-tree").setup({
  view = { width = 35 },
  update_focused_file = { enable = true }, -- highlight the current file in the tree
  renderer = { group_empty = true }        -- show src/main/java as one line
})

map("n", "<leader>e", "<cmd>NvimTreeToggle<CR>", { desc = "File tree" })
map("n", "<leader>E", "<cmd>NvimTreeFindFile<CR>", { desc = "Show current file in tree" })
