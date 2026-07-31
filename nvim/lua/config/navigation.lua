-- Harpoon
local harpoon = require("harpoon")
harpoon:setup()
vim.keymap.set("n", "<leader>a", function()
  harpoon:list():add()
  vim.notify('File added to Harpoon!')
end)
vim.keymap.set("n", "<C-e>", function() harpoon.ui:toggle_quick_menu(harpoon:list()) end)
-- Highlight current file in the harpoon buffer list
local harpoon_extensions = require("harpoon.extensions")
harpoon:extend(harpoon_extensions.builtins.highlight_current_file())

-- Add vim.notify text for vim-bookmarks commands
vim.keymap.set("n", "mc", function()
  vim.cmd("BookmarkClear")
  vim.notify('Cleared bookmarks in the current buffer!')
end)
vim.keymap.set("n", "mx", function()
  vim.cmd("BookmarkClearAll")
  vim.notify('Cleared bookmarks in the all buffers!')
end)

vim.keymap.set("n", "]t", function()
  require("todo-comments").jump_next({ keywords = { "TODO" } })
end, { desc = "Next todo comment" })

vim.keymap.set("n", "[t", function()
  require("todo-comments").jump_prev({ keywords = { "TODO" } })
end, { desc = "Previous todo comment" })

-- Map s to :w in normal mode (overrides default s - delete char and insert)
vim.keymap.set('n', 's', '<Cmd>w<CR>', { desc = 'Save file' })

-- Map q to :q in normal mode (disables macro recording)
vim.keymap.set('n', 'q', '<Cmd>q<CR>', { desc = 'Quit current window' })

-- Close Quickfix window
vim.keymap.set('n', '<leader>q', function()
	vim.cmd('cclose')
end, { desc = 'Close Quickfix window' })

-- Show line numbers in directory tree view
vim.api.nvim_create_autocmd("FileType", {
  pattern = "netrw",
  callback = function()
    vim.opt_local.number = true
    vim.opt_local.relativenumber = true
  end,
})

-- Tree structure of a file
require("aerial").setup({
  on_attach = function(bufnr)
    vim.keymap.set("n", "{", "<cmd>AerialPrev<CR>", { buffer = bufnr })
    vim.keymap.set("n", "}", "<cmd>AerialNext<CR>", { buffer = bufnr })
  end,
  layout = {
    default_direction = 'prefer_left',
    max_width = { 50, 0.3 },
    min_width = 50
  }
})
vim.keymap.set("n", "<leader>m", "<cmd>AerialToggle!<CR>", { desc = 'Toggle file Map' })
