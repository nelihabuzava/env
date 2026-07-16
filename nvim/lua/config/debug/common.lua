require('config.debug.adapters.typescript')
require('config.debug.adapters.php')

vim.fn.sign_define("DapBreakpoint", { text = "🛑", texthl = "", linehl = "", numhl = "" })

vim.keymap.set('n', '<leader>db', function()
	require('dap').toggle_breakpoint()
end, { desc = 'Set Debug Breakpoint' })
vim.keymap.set('n', '<leader>dc', function()
	require('dap').continue()
end, { desc = 'Continue Debug Execution (Resume / Start)' })

local widgets = require("dap.ui.widgets")
vim.keymap.set("n", "I", widgets.hover, { desc = "Debug: Inspect variable" })
vim.keymap.set("v", "I", widgets.hover, { desc = "Debug: Inspect selection" })
-- Close debug window on Esc or q
vim.api.nvim_create_autocmd("FileType", {
    pattern = "dap-float",
    callback = function()
        vim.api.nvim_buf_set_keymap(0, "n", "q", "<cmd>close!<CR>", { noremap = true, silent = true })
        vim.api.nvim_buf_set_keymap(0, "n", "<Esc>", "<cmd>close!<CR>", { noremap = true, silent = true })
    end
})
