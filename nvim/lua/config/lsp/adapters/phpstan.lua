-- PHPStan linting via nvim-lint
-- Runs PHPStan on save and pipes errors into Neovim diagnostics

local lint = require('lint')

-- Register PHPStan as the linter for PHP files
lint.linters_by_ft = lint.linters_by_ft or {}
lint.linters_by_ft['php'] = { 'phpstan' }

-- Utility: check if phpstan is available (local vendor/bin or global)
local function phpstan_available()
  local local_bin = vim.fn.fnamemodify('vendor/bin/phpstan', ':p')
  if vim.loop.fs_stat(local_bin) then
    return true
  end
  return vim.fn.executable('phpstan') == 1
end

-- Run linters on file open and save (only if phpstan is available)
local lint_group = vim.api.nvim_create_augroup('PhpStanLint', { clear = true })

vim.api.nvim_create_autocmd({ 'BufReadPost', 'BufWritePost' }, {
  group = lint_group,
  pattern = '*.php',
  callback = function()
    if phpstan_available() then
      lint.try_lint('phpstan')
    end
  end,
})
