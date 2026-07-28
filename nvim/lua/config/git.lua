-- Git Blame
local git_blame = require('gitblame')
git_blame.setup({
	message_template = "<date> • <summary> • <author>",
        date_format = "%r",
})
-- Git Blame Custom Floating window
vim.keymap.set('n', '<leader>gb', function()
	vim.lsp.util.open_floating_preview({
		git_blame.get_current_blame_text()
	})
end, { desc = 'Open Git Blame Custom Floating window' })
vim.keymap.set('n', '<leader>go', function()
	git_blame.open_commit_url()
end, { desc = 'Open Git Commit URL' })

-- Neogit
require('neogit').setup({
	kind = "floating",
	disable_signs = false, 
	signs = {
    -- Customize section and hunk indicators to look like clean framing lines
    hunk = { "┬", "┴" }, 
    item = { "├", "└" },
    section = { "❯", "▼" }
  },
})

vim.keymap.set('n', '<leader>gg', ':Neogit<CR>', { desc = 'Open Neogit' })
vim.keymap.set('n', '<leader>gc', ':Neogit commit<CR>', { desc = 'Neogit Commit' })

local wrap_group = vim.api.nvim_create_augroup("NeogitDiffWrapFix", { clear = true })

vim.api.nvim_create_autocmd({ "FileType", "BufWinEnter" }, {
  group = wrap_group,
  pattern = { "git", "diff", "NeogitStatus" },
  callback = function()
    -- Schedule forces execution safely out of Neovim's override loop
    vim.schedule(function()
      vim.wo.wrap = true
      vim.wo.breakindent = true
      vim.wo.linebreak = true
    end)
  end,
})
