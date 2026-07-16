return {
	{
		-- Treesitter-powered syntax highlighting for diffs
		'barrettruth/diffs.nvim',
		init = function()
			vim.g.diffs = {
				integrations = {
					neogit = true,
				},
				highlights = {
					overrides = {
						DiffsAdd = { bg = "#d0ffd0" },
						DiffsDelete = { bg = "#ffd0d0" },
						DiffsAddText = { bg = "#a0e0a0" },
						DiffsDeleteText = { bg = "#e0a0a0" },
						DiffsAddBar = { fg = "#48A111", bg = "#d0ffd0" },
						DiffsDeleteBar = { fg = "#C40C0C", bg = "#ffd0d0" },
						DiffsDiffChange = { bg = "#fffacd" },
						DiffsDiffText = { bg = "#fff3a0" },
					},
				},
			}
		end,
	},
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
