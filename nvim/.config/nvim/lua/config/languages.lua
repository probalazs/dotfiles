-- Language servers: one section per language, enabled at the bottom

-- C ---------------------------------------------------------------------------

vim.lsp.config("clangd", {
  cmd = {
    (vim.env.HOMEBREW_PREFIX or "/opt/homebrew") .. "/opt/llvm/bin/clangd",
    "--background-index", -- index the whole project in the background
    "--clang-tidy",       -- extra lint checks
  },
  filetypes = { "c", "cpp" },
  root_markers = { ".clangd", "compile_commands.json", ".git" },
})

-- Python ----------------------------------------------------------------------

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

-- Lua -------------------------------------------------------------------------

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

-- Go --------------------------------------------------------------------------

vim.lsp.config("gopls", {
  cmd = { "gopls" },
  filetypes = { "go", "gomod", "gowork", "gotmpl" },
  root_markers = { "go.work", "go.mod", ".git" },
  settings = {
    gopls = { staticcheck = true }, -- extra analysis, like clang-tidy for Go
  },
})

-- TypeScript ------------------------------------------------------------------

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

-- Enable ----------------------------------------------------------------------

vim.lsp.enable({ "clangd", "basedpyright", "ruff", "lua_ls", "gopls", "tsc", "ts_ls" })
