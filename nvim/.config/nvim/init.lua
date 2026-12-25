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

-- Leader must be set before any mapping that uses it (and before plugins)
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- autocomplete
vim.o.completeopt = "menuone,noselect,popup,fuzzy"
vim.o.complete = ".,w,b"  -- words; also what <C-n> uses in every buffer
vim.o.autocomplete = true -- open the menu automatically as you type
local map = vim.keymap.set

-- Esc in normal mode also clears search highlighting
map("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })

-- System clipboard on demand (useful if you left 'clipboard' off in Step 1)
map({ "n", "v" }, "<leader>y", [["+y]], { desc = "Yank to system clipboard" })
map("n", "<leader>Y", [["+Y]], { desc = "Yank line to system clipboard" })
map({ "n", "v" }, "<leader>p", [["+p]], { desc = "Paste from system clipboard" })

-- Move selected lines up/down in visual mode, re-indenting as they move
map("v", "J", ":m '>+1<CR>gv=gv", { desc = "Move selection down" })
map("v", "K", ":m '<-2<CR>gv=gv", { desc = "Move selection up" })

-- Completion menu: Tab / Shift-Tab to move, Enter to accept
local function pum_visible()
  return vim.fn.pumvisible() == 1
end

map("i", "<Tab>", function()
  if pum_visible() then
    return "<C-n>"
  elseif vim.snippet.active({ direction = 1 }) then
    return "<Cmd>lua vim.snippet.jump(1)<CR>"
  end
  return "<Tab>"
end, { expr = true, desc = "Next completion / snippet field" })

map("i", "<S-Tab>", function()
  if pum_visible() then
    return "<C-p>"
  elseif vim.snippet.active({ direction = -1 }) then
    return "<Cmd>lua vim.snippet.jump(-1)<CR>"
  end
  return "<S-Tab>"
end, { expr = true, desc = "Previous completion / snippet field" })

map("i", "<CR>", function()
  -- Accept only if an item is actually selected; otherwise a normal newline
  if pum_visible() and vim.fn.complete_info({ "selected" }).selected ~= -1 then
    return "<C-y>"
  end
  return "<CR>"
end, { expr = true, desc = "Accept completion or newline" })

-- autocommands
local group = vim.api.nvim_create_augroup("user_config", { clear = true })
--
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

-- navigation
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

-- grep + quickfix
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

-- fuzzy finder
vim.pack.add({
  "https://github.com/ibhagwan/fzf-lua",
})

local fzf = require("fzf-lua")
fzf.setup({})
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

-- treesitter
-- Treat .h files as C, not C++ (Vim's default guess is C++)
vim.g.c_syntax_for_h = true

vim.api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = { "c", "lua", "python" },
  desc = "Enable treesitter highlighting and folding",
  callback = function(args)
    if not pcall(vim.treesitter.start, args.buf) then
      return -- no parser (yet), keep regex highlighting
    end
    vim.wo.foldmethod = "expr"
    vim.wo.foldexpr = "v:lua.vim.treesitter.foldexpr()"
  end,
})

-- Start with all folds open; close them yourself when you want to
vim.o.foldlevelstart = 99

-- LSP
vim.lsp.config("clangd", {
  cmd = {
    vim.env.HOMEBREW_PREFIX .. "/opt/llvm/bin/clangd",
    "--background-index", -- index the whole project in the background
    "--clang-tidy",       -- extra lint checks
  },
  filetypes = { "c", "cpp" },
  root_markers = { ".clangd", "compile_commands.json", ".git" },
})

-- Buffer-local keymaps, only in buffers that have an LSP attached
vim.api.nvim_create_autocmd("LspAttach", {
  group = group,
  desc = "LSP keymaps",
  callback = function(args)
    local function opts(desc)
      return { buf = args.buf, desc = desc }
    end
    map("n", "gd", vim.lsp.buf.definition, opts("Go to definition"))
    map("n", "<leader>s", fzf.lsp_document_symbols, opts("Symbols in file"))
    map("n", "<leader>S", fzf.lsp_live_workspace_symbols, opts("Symbols in project"))

    local client = vim.lsp.get_client_by_id(args.data.client_id)

    -- Let basedpyright handle hover docs; ruff's are only lint rule docs
    if client and client.name == "ruff" then
      client.server_capabilities.hoverProvider = false
    end

    if client and client:supports_method("textDocument/completion") then
      -- turn off local complete for lsp
      vim.bo[args.buf].autocomplete = false
      -- Trigger on every identifier character, plus the server's own triggers
      local chars = {}
      for c in ("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_"):gmatch(".") do
        table.insert(chars, c)
      end
      local provider = client.server_capabilities.completionProvider
      vim.list_extend(chars, provider.triggerCharacters or {})
      provider.triggerCharacters = chars

      vim.lsp.completion.enable(true, client.id, args.buf, { autotrigger = true })
    end
    map("i", "<C-Space>", vim.lsp.completion.get, opts("Trigger completion"))

    -- Format on save, if this server can format
    if client and client:supports_method("textDocument/formatting") then
      vim.api.nvim_create_autocmd("BufWritePre", {
        group = vim.api.nvim_create_augroup("lsp_format_" .. args.buf, { clear = true }),
        buffer = args.buf,
        desc = "Format on save",
        callback = function()
          vim.lsp.buf.format({ bufnr = args.buf, id = client.id, timeout_ms = 1000 })
        end,
      })
    end
    map("n", "<leader>cf", vim.lsp.buf.format, opts("Format file"))
  end,
})

-- autocomplete only in buffers without an LSP that does completion
vim.api.nvim_create_autocmd({ "BufEnter", "LspAttach" }, {
  group = group,
  desc = "autocomplete only without LSP",
  callback = function(args)
    local lsp = vim.lsp.get_clients({ bufnr = args.buf, method = "textDocument/completion" })
    vim.o.autocomplete = #lsp == 0
  end,
})

-- diagnostics
-- Rounded borders on all floating windows (diagnostics, hover K, signature help)
vim.o.winborder = "rounded"

vim.diagnostic.config({
  severity_sort = true, -- errors before warnings when several are on a line
  underline = true,
  signs = true,
  virtual_text = { spacing = 2, source = "if_many" },
  float = { source = true }, -- show which tool reported it (clangd vs clang-tidy)
})

-- Toggle detailed messages below the current line (good for long C errors)
map("n", "<leader>dl", function()
  local on = vim.diagnostic.config().virtual_lines
  vim.diagnostic.config({ virtual_lines = not on and { current_line = true } or false })
end, { desc = "Toggle diagnostic lines" })

map("n", "<leader>dd", fzf.diagnostics_document, { desc = "Diagnostics in file" })
map("n", "<leader>dw", fzf.diagnostics_workspace, { desc = "Diagnostics in project" })
map("n", "<leader>dq", vim.diagnostic.setqflist, { desc = "Diagnostics to quickfix" })

-- git signs
vim.pack.add({
  "https://github.com/lewis6991/gitsigns.nvim",
})

require("gitsigns").setup({
  on_attach = function(bufnr)
    local gs = require("gitsigns")
    local function opts(desc)
      return { buf = bufnr, desc = desc }
    end
    map("n", "]h", function() gs.nav_hunk("next") end, opts("Next hunk"))
    map("n", "[h", function() gs.nav_hunk("prev") end, opts("Previous hunk"))
    map("n", "<leader>hp", gs.preview_hunk, opts("Preview hunk"))
    map("n", "<leader>hs", gs.stage_hunk, opts("Stage hunk"))
    map("n", "<leader>hr", gs.reset_hunk, opts("Reset hunk"))
    map("n", "<leader>hb", gs.blame_line, opts("Blame line"))
  end,
})

-- debugging
vim.pack.add({
  "https://github.com/mfussenegger/nvim-dap",
})

local dap = require("dap")
local widgets = require("dap.ui.widgets")

-- How to start the debug adapter (like `cmd` for an LSP server)
dap.adapters.lldb = {
  type = "executable",
  command = (vim.env.HOMEBREW_PREFIX or "/opt/homebrew") .. "/opt/lldb/bin/lldb-dap",
  name = "lldb",
}

-- What to debug in C files
dap.configurations.c = {
  {
    name = "Launch",
    type = "lldb",
    request = "launch",
    program = function()
      return vim.fn.input("Executable: ", vim.fn.getcwd() .. "/build/", "file")
    end,
    args = function()
      return vim.split(vim.fn.input("Args: "), " ", { trimempty = true })
    end,
    cwd = "${workspaceFolder}",
  },
}

map("n", "<F5>", dap.continue, { desc = "Debug: start/continue" })
map("n", "<F9>", dap.toggle_breakpoint, { desc = "Debug: toggle breakpoint" })
map("n", "<F10>", dap.step_over, { desc = "Debug: step over" })
map("n", "<F11>", dap.step_into, { desc = "Debug: step into" })
map("n", "<F12>", dap.step_out, { desc = "Debug: step out" })
map("n", "<leader>xr", dap.repl.open, { desc = "Debug: REPL" })
map("n", "<leader>xh", widgets.hover, { desc = "Debug: value under cursor" })
map("n", "<leader>xs", function() widgets.sidebar(widgets.scopes).open() end,
  { desc = "Debug: variables sidebar" })

dap.adapters.delve = {
  type = "server",
  port = "${port}",
  executable = { command = "dlv", args = { "dap", "-l", "127.0.0.1:${port}" } },
}

dap.configurations.go = {
  { type = "delve", name = "Debug file", request = "launch", program = "${file}" },
}

-- Neovide (GUI) settings; ignored in terminal Neovim
if vim.g.neovide then
  vim.o.guifont = "JetBrains Mono:h14"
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

-- terminal
-- Double Esc leaves terminal mode (single Esc still reaches programs like fzf)
map("t", "<Esc><Esc>", [[<C-\><C-n>]], { desc = "Exit terminal mode" })

local term = { buf = nil, win = nil, pos = nil, size = {} }

local function open_window(pos)
  if pos == "right" then
    vim.cmd("botright vsplit")
    vim.cmd("vertical resize " .. (term.size.right or math.floor(vim.o.columns * 0.4)))
  else
    vim.cmd("botright split")
    vim.cmd("resize " .. (term.size.bottom or math.floor(vim.o.lines * 0.3)))
  end
end

-- Just before the terminal window closes, record where it was and how big
vim.api.nvim_create_autocmd("WinClosed", {
  group = group,
  desc = "Remember terminal position and size",
  callback = function(args)
    local win = tonumber(args.match)
    if win ~= term.win then
      return
    end
    local width = vim.api.nvim_win_get_width(win)
    if width < vim.o.columns then
      term.pos = "right"
      term.size.right = width
    else
      term.pos = "bottom"
      term.size.bottom = vim.api.nvim_win_get_height(win)
    end
    term.win = nil
  end,
})

local function toggle_terminal(pos)
  if term.win and vim.api.nvim_win_is_valid(term.win) then
    vim.api.nvim_win_hide(term.win) -- WinClosed records position and size
    if pos == nil or pos == term.pos then
      return
    end
  end

  -- Requested side, else where it was last time, else decide by width
  pos = pos or term.pos or (vim.o.columns >= 180 and "right" or "bottom")

  open_window(pos)
  if term.buf and vim.api.nvim_buf_is_valid(term.buf) then
    vim.api.nvim_win_set_buf(0, term.buf)
  else
    vim.cmd.terminal()
    term.buf = vim.api.nvim_get_current_buf()
  end
  term.win = vim.api.nvim_get_current_win()
  term.pos = pos
  vim.cmd.startinsert()
end

map({ "n", "t" }, "<C-/>", function() toggle_terminal() end, { desc = "Toggle terminal" })

-- surround + autopairs (mini.nvim)
vim.pack.add({
  "https://github.com/nvim-mini/mini.nvim",
})

require("mini.surround").setup()
require("mini.pairs").setup()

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

-- extra treesitter parsers
-- After nvim-treesitter itself updates, rebuild parsers so they match its queries
vim.api.nvim_create_autocmd("PackChanged", {
  group = group,
  desc = "Update treesitter parsers",
  callback = function(args)
    if args.data.spec.name == "nvim-treesitter" and args.data.kind == "update" then
      vim.cmd.packadd("nvim-treesitter")
      vim.cmd("TSUpdate")
    end
  end,
})

vim.pack.add({
  { src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },
})

-- Parsers Neovim doesn't ship (C and Lua are built in, so not listed)
require("nvim-treesitter").install({ "python" })

-- Incremental selection: Alt-o grows, Alt-i shrinks
map("n", "<A-o>", "van", { remap = true, desc = "Start/expand selection" })
map("x", "<A-o>", "an", { remap = true, desc = "Expand selection" })
map("x", "<A-i>", "in", { remap = true, desc = "Shrink selection" })

-- Python
vim.lsp.config("basedpyright", {
  cmd = { "basedpyright-langserver", "--stdio" },
  filetypes = { "python" },
  root_markers = { "pyproject.toml", "setup.py", "requirements.txt", ".git" },
  settings = {
    basedpyright = {
      disableOrganizeImports = true,   -- ruff does imports
      analysis = {
        typeCheckingMode = "standard", -- default "recommended" is very strict
      },
    },
  },
})

vim.lsp.config("ruff", {
  cmd = { "ruff", "server" },
  filetypes = { "python" },
  root_markers = { "pyproject.toml", "ruff.toml", ".ruff.toml", ".git" },
})

vim.lsp.config("lua_ls", {
  cmd = { "lua-language-server" },
  filetypes = { "lua" },
  root_markers = { ".luarc.json", ".luarc.jsonc", ".git" },
  settings = {
    Lua = {
      runtime = { version = "LuaJIT" }, -- the Lua Neovim runs
      workspace = {
        checkThirdParty = false,
        library = { vim.env.VIMRUNTIME }, -- teach it the vim.* API
      },
    },
  },
})

vim.lsp.config("gopls", {
  cmd = { "gopls" },
  filetypes = { "go", "gomod", "gowork", "gotmpl" },
  root_markers = { "go.work", "go.mod", ".git" },
  settings = {
    gopls = { staticcheck = true }, -- extra analysis, like clang-tidy for Go
  },
})

-- TypeScript: TS 7+ uses tsc's built-in server, older versions typescript-language-server.
-- Both prefer the project's own TypeScript.
local ts_filetypes = { "typescript", "typescriptreact", "javascript", "javascriptreact" }

local function ts_root(bufnr)
  return vim.fs.root(bufnr, { "tsconfig.json", "jsconfig.json", "package.json", ".git" })
end

-- Major version of the project's TypeScript, or nil if it has none installed
local function ts_major(root)
  local ok, lines = pcall(vim.fn.readfile, root .. "/node_modules/typescript/package.json")
  if not ok then
    return nil
  end
  local ok_json, pkg = pcall(vim.json.decode, table.concat(lines, "\n"))
  if not ok_json or not pkg.version then
    return nil
  end
  return tonumber(pkg.version:match("^(%d+)"))
end

vim.lsp.config("tsc", {
  -- Prefer the project's own tsc; fall back to Homebrew's
  cmd = function(dispatchers, config)
    local root = config and config.root_dir
    local local_tsc = root and (root .. "/node_modules/.bin/tsc")
    local bin = (local_tsc and vim.fn.executable(local_tsc) == 1) and local_tsc or "tsc"
    return vim.lsp.rpc.start({ bin, "--lsp", "--stdio" }, dispatchers, { cwd = root })
  end,
  filetypes = ts_filetypes,
  root_dir = function(bufnr, on_dir)
    local root = ts_root(bufnr)
    -- TS 7+, or no local TypeScript at all (then Homebrew's TS 7 is used)
    if root and (ts_major(root) or 7) >= 7 then
      on_dir(root)
    end
  end,
})

vim.lsp.config("ts_ls", {
  -- Homebrew's server; it uses the project's node_modules/typescript by itself
  cmd = { "typescript-language-server", "--stdio" },
  filetypes = ts_filetypes,
  root_dir = function(bufnr, on_dir)
    local root = ts_root(bufnr)
    local major = root and ts_major(root)
    if major and major < 7 then
      on_dir(root)
    end
  end,
})

vim.lsp.enable({ "clangd", "basedpyright", "ruff", "lua_ls", "gopls", "tsc", "ts_ls" })

-- Undo tree (built in since 0.12)
vim.cmd.packadd("nvim.undotree")
map("n", "<leader>u", "<cmd>Undotree<CR>", { desc = "Undo tree" })

-- Detect indentation from file content
vim.pack.add({
  "https://github.com/NMAC427/guess-indent.nvim",
})
require("guess-indent").setup({})

-- File explorer
vim.pack.add({
  "https://github.com/stevearc/oil.nvim",
})

require("oil").setup({
  default_file_explorer = true, -- `nvim .` and `:e dir/` open oil
  delete_to_trash = true,       -- deletes go to the macOS Trash
  view_options = { show_hidden = true },
  keymaps = {
    ["<C-h>"] = false, -- keep your window navigation
    ["<C-l>"] = false,
  },
})

map("n", "-", "<cmd>Oil<CR>", { desc = "Open parent directory" })

-- Git
map("n", "<leader>G", function()
  vim.cmd.tabnew()
  vim.fn.jobstart({ "lazygit" }, {
    term = true,
    on_exit = function() vim.cmd("silent! tabclose") end,
  })
  -- lazygit uses Esc a lot: send it straight through in this buffer
  map("t", "<Esc>", "<Esc>", { buf = 0, nowait = true })
  vim.cmd.startinsert()
end, { desc = "Lazygit" })

-- Formatting: conform runs Prettier, and falls back to the LSP for other languages
vim.pack.add({
  "https://github.com/stevearc/conform.nvim",
})

local prettier = { "prettier" }
require("conform").setup({
  formatters_by_ft = {
    typescript = prettier,
    typescriptreact = prettier,
    javascript = prettier,
    javascriptreact = prettier,
    json = prettier,
    css = prettier,
    markdown = prettier,
  },
  formatters = {
    prettier = { require_cwd = true }, -- only in projects with a Prettier config
  },
  format_on_save = { timeout_ms = 1000, lsp_format = "fallback" },
})

map("n", "<leader>cf", function()
  require("conform").format({ lsp_format = "fallback" })
end, { desc = "Format file" })
