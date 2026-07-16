-- Toggleterm configuration
-- Floating / pane terminal within nvim

local Terminal = require("toggleterm.terminal").Terminal

-- Toggle a floating terminal in the current buffer's directory
local function toggle_float_in_cwd()
  local cwd = vim.fn.expand("%:p:h")
  if cwd == "" then
    cwd = vim.fn.getcwd()
  end
  local term = Terminal:new({
    direction = "float",
    dir = cwd,
  })
  term:toggle()
end

-- Toggle a horizontal terminal in the current buffer's directory
local function toggle_horizontal_in_cwd()
  local cwd = vim.fn.expand("%:p:h")
  if cwd == "" then
    cwd = vim.fn.getcwd()
  end
  local term = Terminal:new({
    direction = "horizontal",
    dir = cwd,
    size = 15,
  })
  term:toggle()
end

-- Terminal keymaps
-- <C-\> is already set as open_mapping in the plugin spec for a basic terminal
-- These are additional ergonomic keymaps:

-- <leader>tt - toggle floating terminal (cd to current buffer's dir)
vim.keymap.set("n", "<leader>tt", toggle_float_in_cwd, { desc = "Toggle floating terminal (cd to buffer dir)" })

-- <leader>th - toggle horizontal terminal (cd to current buffer's dir)
vim.keymap.set("n", "<leader>th", toggle_horizontal_in_cwd, { desc = "Toggle horizontal terminal (cd to buffer dir)" })

-- In terminal mode: <Esc><Esc> to go back to normal mode
vim.keymap.set("t", "<Esc><Esc>", [[<C-\><C-n>]], { desc = "Exit terminal mode" })
