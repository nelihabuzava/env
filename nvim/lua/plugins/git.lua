return {
	{
		-- Adds git related signs to the gutter, as well as utilities for managing changes
		-- See `:help gitsigns` to understand what the configuration keys do
		'lewis6991/gitsigns.nvim',
		version = '2.0.0',
		opts = {
			signs = {
				add = { text = '┃' },
				change = { text = '┃' },
				delete = { text = '┃' },
				topdelete = { text = '‾' },
				changedelete = { text = '~' },
				untracked = { text = '┆' },
			},
		},
  	},
	{
		-- Git Blame
		'f-person/git-blame.nvim',
		commit = '5c536e2d4134d064aa3f41575280bc8a2a0e03d7'
	},
	{
		-- Git UI
		'NeogitOrg/neogit',
		commit = 'f8674ec894315c02449b61c9de9a116c5aafeb90',
		dependencies = {
      			{ "nvim-lua/plenary.nvim", version = '0.1.4' },
			{
				'sindrets/diffview.nvim',
				commit = '4516612fe98ff56ae0415a259ff6361a89419b0a'
			}
		},
		config = function()
			require('neogit').setup()
		end,
	},
}
