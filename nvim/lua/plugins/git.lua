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
			linehl = true,
			on_attach = function(bufnr)
				local cache = require('gitsigns.cache')

				-- Namespace for deleted-line virtual lines
				local ns = vim.api.nvim_create_namespace('gitsigns_delete_virt')

				-- Subtle red highlight for the thin horizontal delete line
				vim.api.nvim_set_hl(0, 'GitSignsDeleteVirtLine', { fg = '#e07070' })

				local function update_delete_lines()
					-- Clear previous virtual lines
					vim.api.nvim_buf_clear_namespace(bufnr, ns, 0, -1)

					-- Get hunks from the gitsigns cache
					local bcache = cache.cache[bufnr]
					if not bcache or not bcache.hunks then return end

					-- Get window width
					local win_width = 80
					for _, win in ipairs(vim.api.nvim_list_wins()) do
						if vim.api.nvim_win_get_buf(win) == bufnr then
							win_width = vim.api.nvim_win_get_width(win)
							break
						end
					end

					-- A thin line character repeated to fill the window width
					local line_str = string.rep('─', win_width)

					for _, hunk in ipairs(bcache.hunks) do
						if hunk.type == 'delete' then
							-- For a delete hunk: hunk.added.start is the line AFTER
							-- the deletion in the current buffer. The removed lines
							-- existed at position hunk.removed.start in the old file.
							-- We add a virtual line BEFORE the first new line to show
							-- where the deleted lines were.
							local insert_before = hunk.added.start
							if insert_before and insert_before > 0 then
								-- virt_lines places lines BEFORE the given line
								-- Each hunk can have multiple removed lines, but we
								-- show just one thin line per hunk to keep it clean
								vim.api.nvim_buf_set_extmark(bufnr, ns, insert_before - 1, 0, {
									virt_lines = {
										{ { line_str, 'GitSignsDeleteVirtLine' } },
									},
									priority = 200,
								})
							end
						end
					end
				end

				-- Update when gitsigns refreshes or window changes
				vim.api.nvim_create_autocmd({ 'User', 'BufEnter', 'WinResized' }, {
					buffer = bufnr,
					group = vim.api.nvim_create_augroup('gitsigns_delete_virt_' .. bufnr, { clear = true }),
					callback = function(ev)
						if ev.event == 'User' and ev.match ~= 'GitSignsUpdate' then return end
						update_delete_lines()
					end,
				})
			end,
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
			require('neogit').setup({
				kind = "floating",
			})
		end,
	},
}
