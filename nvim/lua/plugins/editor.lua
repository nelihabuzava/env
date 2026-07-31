return {
	-- Show parent function / method on top of the editor
	{ "nvim-treesitter/nvim-treesitter-context", version = "1.0.0" },

	-- Linter framework - runs external linters and pipes results into diagnostics
	{
		'mfussenegger/nvim-lint',
		commit = 'a219b2c9e5b4765e5c845aba119dad55806fcaf1',
	},

	-- Highlight todo, notes, etc in comments
	{
		'folke/todo-comments.nvim',
		version = "1.5.0",
		event = 'VimEnter',
		dependencies = {
			{ 'nvim-lua/plenary.nvim', version = '0.1.4' }
		},
		opts = {
			signs = false,
			keywords = {
				TODO = { color = "warning" },
  			},
		}
	},
	{
		'nvim-lualine/lualine.nvim',
		commit = '8811f3f3f4dc09d740c67e9ce399e7a541e2e5b2',
		dependencies = {
			{
				'nvim-tree/nvim-web-devicons',
				commit = '95b7a002d5dba1a42eb58f5fac5c565a485eefd0'
			}
		}
	},
	-- Debugger
	{
		'mfussenegger/nvim-dap',
		version = "0.10.0",
		lazy = true,
		dependencies = {
			-- lazy spec to build "microsoft/vscode-js-debug" from source
			{
				"microsoft/vscode-js-debug",
				tag = "v1.97.0",
				build = "npm i --ignore-scripts && npm run compile dapDebugServer && mv dist out"
			},
			-- If setup times out: manually go to `~/.local/share/nvim/lazy/vscode-php-debug` and run build steps
			{
				'xdebug/vscode-php-debug',
				tag = 'v1.40.1',
				build = 'npm install && npm run build'
			}
		},
	},
  -- Indent Lines Highlight
  {
    'shellraining/hlchunk.nvim',
    commit = '06f51922ca43d5cdacf96725c106405fe064c59e',
    event = { "BufReadPre", "BufNewFile" },
  },
  -- Bookmarks
  {
    'MattesGroeger/vim-bookmarks',
    commit = '9cc5fa7ecc23b052bd524d07c85356c64b92aeef'
  },
  -- Harpoon
  {
    "ThePrimeagen/harpoon",
    branch = "harpoon2",
    dependencies = { "nvim-lua/plenary.nvim", version = '.0.1.4' },
    commit = '87b1a3506211538f460786c23f98ec63ad9af4e5'
  },
  -- Smear Cursor - animate cursor movement with a smooth smear effect
  {
    "sphamba/smear-cursor.nvim",
    commit = '9e9378d6ee34bb3782e0e8c63d9ec8ca618b479b',
    opts = {},
  },
  -- Comment code lines using gcc/gc - filetype-aware commenting (//, #, <!--, etc.)
  {
    'numToStr/Comment.nvim',
    commit = 'e30b7f2008e52442154b66f7c519bfd2f1e32acb',
    opts = {},
    keys = {
      { '<leader>/', function() return require('Comment.api').toggle.linewise.current() end, desc = 'Toggle comment', mode = 'n' },
      { '<leader>/', function()
        local esc = vim.api.nvim_replace_termcodes('<ESC>', true, false, true)
        vim.api.nvim_feedkeys(esc, 'nx', false)
        require('Comment.api').toggle.linewise(vim.fn.visualmode())
      end, desc = 'Toggle comment (visual)', mode = 'x' },
    }
  },
  -- Toggle terminal - floating/pane terminal within nvim
  {
    "akinsho/toggleterm.nvim",
    commit = '9a88eae817ef395952e08650b3283726786fb5fb',
    opts = {
      size = 20,
      open_mapping = [[<c-\>]],
      hide_numbers = true,
      shade_filetypes = {},
      shade_terminals = true,
      shading_factor = 2,
      start_in_insert = true,
      persist_size = true,
      direction = "float",
    },
  },
	{
		'sunjon/shade.nvim',
		commit = '4286b5abc47d62d0c9ffb22a4f388b7bf2ac2461'
	},
  -- Show keybindings when typing
  {
    "folke/which-key.nvim",
    version = '3.17.0',
    event = "VeryLazy",
    opts = {
      -- your configuration comes here
      -- or leave it empty to use the default settings
      -- refer to the configuration section below
    },
    keys = {
      {
        "<leader>?",
        function()
          require("which-key").show({ global = false })
        end,
        desc = "Buffer Local Keymaps (which-key)",
      },
    },
  },

  -- Tree structure of a File
  {
    'stevearc/aerial.nvim',
    branch = 'nvim-0.11',
    opts = {},
    dependencies = {
       "nvim-treesitter/nvim-treesitter",
       "nvim-tree/nvim-web-devicons"
    },
  }

}
