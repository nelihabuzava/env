-- Set leader key to Space
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- Keep 1 second (1000ms) for multi-key hotkeys like <leader>ab
vim.o.timeoutlen = 1000 

-- Make <Esc> switch modes instantly (50ms)
vim.o.ttimeoutlen = 50

require("config.lazy")

-- Load .vimrc file
vim.cmd("runtime ./.vimrc")

require("config.theme")
require("config.search")
require("config.copy-paste")
require("config.lsp.common")
require("config.indent-fold")
require("config.git")
require("config.debug.common")
require("config.navigation")
require("config.terminal")

