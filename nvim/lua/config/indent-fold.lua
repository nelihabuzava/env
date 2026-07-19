-- Tabbing and Indentation
vim.o.shiftwidth = 2
vim.o.tabstop = 2
vim.o.softtabstop = 2
vim.o.expandtab = true

require('guess-indent').setup {}

-- In visual line mode (V), Tab indents the selection, Shift-Tab unindents
-- Using > and < with gv to re-select so you can keep pressing Tab
vim.keymap.set('x', '<Tab>', '>', { desc = 'Indent selected lines' })
vim.keymap.set('x', '<S-Tab>', '<', { desc = 'Unindent selected lines' })

-- Setup treesitter for AST folding
require'nvim-treesitter.configs'.setup {
  ensure_installed = {
    "javascript",
    "typescript",
    "tsx",
    "html",
    "lua",
    "markdown",
    "python",
    "yaml",
    "php",
    "php_only",
  },
  highlight = { enable = true },
  indent = { enable = false },
}

-- Plugin to show parent function / method on top of the editor
require'treesitter-context'.setup{
  enable = true, -- Enable this plugin (Can be enabled/disabled later via commands)
  multiwindow = false, -- Enable multiwindow support.
  max_lines = 0, -- How many lines the window should span. Values <= 0 mean no limit.
  min_window_height = 0, -- Minimum editor window height to enable context. Values <= 0 mean no limit.
  line_numbers = true,
  multiline_threshold = 20, -- Maximum number of lines to show for a single context
  trim_scope = 'outer', -- Which context lines to discard if `max_lines` is exceeded. Choices: 'inner', 'outer'
  mode = 'cursor',  -- Line used to calculate context. Choices: 'cursor', 'topline'
  -- Separator between context and content. Should be a single character string, like '-'.
  -- When separator is set, the context will only show up when there are at least 2 lines above cursorline.
  separator = nil,
  zindex = 20, -- The Z-index of the context window
  on_attach = nil, -- (fun(buf: integer): boolean) return false to disable attaching
}

-- Folding
-- Use treesitter-based folding for accurate AST-level folds (folds whole methods,
-- not just indent blocks). However, the parser may not be attached when the buffer
-- is first opened, so we schedule a fold refresh after the event loop processes.
vim.opt.foldmethod = "expr"
vim.opt.foldexpr = "nvim_treesitter#foldexpr()"
vim.opt.foldlevel = 99
vim.opt.foldlevelstart = 99
vim.opt.foldenable = true

-- Refresh folds after treesitter parser has attached.
-- vim.schedule runs after the event loop, by which point treesitter has parsed.
-- The nvim_treesitter#foldexpr() internal cache keys on buffer changedtick, so
-- we need to modify the buffer to invalidate the cache before running zx.
vim.api.nvim_create_autocmd("BufReadPost", {
  pattern = "*",
  callback = function()
    vim.opt_local.foldmethod = "expr"
    vim.opt_local.foldexpr = "nvim_treesitter#foldexpr()"
    vim.opt_local.foldenable = true
    vim.opt_local.foldlevel = 99
    vim.schedule(function()
      -- zx forces Neovim to re-evaluate the foldexpr for all visible lines.
      -- By this point treesitter has parsed, so the expression returns actual fold levels.
      vim.cmd("normal! zx")
    end)
  end,
})

-- Every wrapped line will continue visually indented (same amount of
-- space as the beginning of that line), thus preserving horizontal
-- blocks of text.
vim.o.breakindent = true

-- Indent Lines Highlight
require("hlchunk").setup({
  chunk = {
    enable = true,
  },
  indent = {
    enable = true,
    -- Rainbow style
    -- style = {
    -- "#FF0000",
    --  "#FF7F00",
    --  "#FFFF00",
    --  "#00FF00",
    --  "#00FFFF",
    --  "#0000FF",
    --  "#8B00FF",
    -- },
  },
  line_num = {
    enable = true,
  },
})
