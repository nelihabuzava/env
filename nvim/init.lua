-- Set leader key to Space
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- Lower timeout for key-sequence ambiguity (e.g. <leader>c prefix for ca/dc/fc/gc).
-- Default 1000ms feels sluggish. 300ms is responsive without breaking quick multi-key.
vim.o.timeoutlen = 300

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

