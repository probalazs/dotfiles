-- Leader must be set before any mapping that uses it (and before plugins)
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Order matters: code uses fzf, which navigation loads
require("config.editor")     -- options, general keymaps, editing plugins, Neovide
require("config.navigation") -- find, grep, quickfix, fzf, file explorer
require("config.code")       -- treesitter, completion, LSP, diagnostics, formatting
require("config.languages")  -- language server for each language
require("config.tools")      -- git, terminal, debugger
