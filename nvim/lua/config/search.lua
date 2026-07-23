function paste_without_new_lines()
	local cb_text = vim.fn.getreg('+')
	local clean_text = cb_text:gsub("[\r\n]+", " ") -- Strips both Unix and Windows newlines
	vim.api.nvim_feedkeys(clean_text, 'n', true)
end

-- Setup Telescope
require('telescope').setup({
	defaults = {
		layout_strategy = "vertical",
		layout_config = {
			vertical = {
				preview_height = 0.4,
				preview_cutoff = 0,
				prompt_position = "top",
				mirror = true,
				height = 0.999
			},
		},
		path_display = {'filename_first'},
		mappings = {
			i = {
				-- Overwrite standard Neovim paste shortcuts inside Telescope (Ctrl-v only)
				["<C-v>"] = paste_without_new_lines,
				-- Overwrite the bracketed paste mode that terminals use for Ctrl-Shift-V
				["<Paste>"] = paste_without_new_lines,
				["<Esc>"] = require("telescope.actions").close,
			},
		},
		-- Substring sorter instead of fuzzy: "abc" won't match "aFbFcF.txt"
			file_sorter = function()
				return require("telescope.sorters").get_substr_matcher()
			end,
	},
	extensions = {
		egrepify = {
			-- For better performance
			results_ts_hl = true,
		}
	}
})

require "telescope".load_extension "egrepify"

-- Wrap Telescope previews
vim.api.nvim_create_autocmd("User", {
	pattern = "TelescopePreviewerLoaded",
	callback = function()
		vim.wo.wrap = true
	end,
})

-- Enable Telescope (finder / search) keymaps
local telescope = require('telescope.builtin')
local egrepify = require('telescope').extensions.egrepify
vim.keymap.set('n', '<leader>fp', telescope.find_files, { desc = 'Telescope find files' })
vim.keymap.set('n', '<leader>ff', function()
	egrepify.egrepify({
		vimgrep_arguments = {
			"rg",
			"--color=never",
			"--no-heading",
			"--with-filename",
			"--line-number",
			"--column",
			"--smart-case",
			-- My excludes
			"-g", "!**/test/**/*",
			"-g", "!**/tests/**/*",
			"-g", "!**/.idea/**/*",
			"-g", "!**/.git/**/*",
			"-g", "!**/node_modules/**/*",
			"-g", "!**/coverage/**/*",
			"-g", "!**/build/**/*",
			"-g", "!**/playwright-report/**/*",
			"-g", "!**/*.log",
			"-g", "!**/package-lock.json",
			"-g", "!**/yarn.lock",
			"-g", "!**/open-api-docs.json",
			"-g", "!**/.next/**/*",
		},
	})
end, { desc = 'Telescope live grep' })

vim.keymap.set('n', '<leader>fc', function()
	egrepify.egrepify({
		vimgrep_arguments = {
			"rg",
			"--color=never",
			"--no-heading",
			"--with-filename",
			"--line-number",
			"--column",
			"--smart-case",
		},
		search_dirs = { vim.fn.expand("%:p:h") }
	})
end, { desc = 'Telescope live grep in current directory' })
vim.keymap.set('n', '<leader>fr', telescope.resume, { desc = 'Resume Telescope search' })

vim.keymap.set('n', '<Esc>', function()
	if vim.v.hlsearch then
		vim.cmd("nohlsearch")
	end
end)

-- Case-insensitive searching UNLESS \C or one or more capital letters in the search term
vim.o.ignorecase = true
vim.o.smartcase = true
