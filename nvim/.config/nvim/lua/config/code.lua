-- Code features for any language; the servers themselves are in languages.lua

local map = vim.keymap.set
local group = vim.api.nvim_create_augroup("user_code", { clear = true })
local fzf = require("fzf-lua")

-- Treesitter ------------------------------------------------------------------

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

-- Completion ------------------------------------------------------------------

vim.o.completeopt = "menuone,noselect,popup,fuzzy"
vim.o.complete = ".,w,b"  -- words; also what <C-n> uses in every buffer
vim.o.autocomplete = true -- open the menu automatically as you type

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

-- LSP -------------------------------------------------------------------------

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
-- (must stay after the LspAttach autocommand above: both set 'autocomplete')
vim.api.nvim_create_autocmd({ "BufEnter", "LspAttach" }, {
  group = group,
  desc = "autocomplete only without LSP",
  callback = function(args)
    local lsp = vim.lsp.get_clients({ bufnr = args.buf, method = "textDocument/completion" })
    vim.o.autocomplete = #lsp == 0
  end,
})

-- Diagnostics -----------------------------------------------------------------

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

-- Formatting ------------------------------------------------------------------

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
