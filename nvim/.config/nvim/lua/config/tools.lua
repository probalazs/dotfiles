-- Tools around the code: git, terminal, debugger

local map = vim.keymap.set
local group = vim.api.nvim_create_augroup("user_tools", { clear = true })

-- Git -------------------------------------------------------------------------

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

-- Terminal --------------------------------------------------------------------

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

-- Debugger (nvim-dap) ---------------------------------------------------------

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
