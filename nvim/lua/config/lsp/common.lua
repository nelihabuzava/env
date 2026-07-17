require("config.lsp.adapters.typescript")
require("config.lsp.adapters.python")
require("config.lsp.adapters.eslint")
require("config.lsp.adapters.php")
require("config.lsp.adapters.phpstan")

-- LSP keymaps
vim.keymap.set('n', '<leader>er', vim.lsp.buf.rename, {})
vim.keymap.set('n', '<leader>nd', vim.lsp.buf.definition, {})
-- Show LSP diagnostic window
vim.keymap.set('n', '<leader>.', vim.diagnostic.open_float, {})

-- Diagnostic UI: place a small severity symbol right after the code on each line
-- (instead of at the far right edge of the window, which virtual_text does).
-- Underline marks the offending code. Open full message with <leader>.
vim.diagnostic.config({
  virtual_text = false,
  signs = true,
  underline = true,
})

-- Place inline markers right after code via extmarks, using virt_text_pos="inline"
local ns = vim.api.nvim_create_namespace("dc_diag_inline")
local severity_symbols = {
  [vim.diagnostic.severity.ERROR] = "●",
  [vim.diagnostic.severity.WARN]  = "◆",
  [vim.diagnostic.severity.INFO]  = "▶",
  [vim.diagnostic.severity.HINT]  = "▶",
}
local severity_hl = {
  [vim.diagnostic.severity.ERROR] = "DiagnosticVirtualTextError",
  [vim.diagnostic.severity.WARN]  = "DiagnosticVirtualTextWarn",
  [vim.diagnostic.severity.INFO]  = "DiagnosticVirtualTextInfo",
  [vim.diagnostic.severity.HINT]  = "DiagnosticVirtualTextHint",
}

local function update_diag_markers()
  vim.api.nvim_buf_clear_namespace(0, ns, 0, -1)
  local diagnostics = vim.diagnostic.get(0)
  -- Collect unique severities per line, keeping highest severity first
  local seen_lines = {}
  for _, d in ipairs(diagnostics) do
    seen_lines[d.lnum] = seen_lines[d.lnum] or {}
    seen_lines[d.lnum][d.severity] = true
  end
  for lnum, severities in pairs(seen_lines) do
    local virt_text = { { "  ", "Normal" } }
    -- Sort by severity: error (1) first, then warn (2), then info (3), hint (4)
    local sorted = {}
    for sev in pairs(severities) do
      table.insert(sorted, sev)
    end
    table.sort(sorted)
    for i, sev in ipairs(sorted) do
      if i > 1 then
        table.insert(virt_text, { " ", "Normal" })
      end
      table.insert(virt_text, { severity_symbols[sev] or "▶", severity_hl[sev] })
    end
    local line_len = #vim.fn.getline(lnum + 1)
    vim.api.nvim_buf_set_extmark(0, ns, lnum, line_len, {
      virt_text = virt_text,
      virt_text_pos = "inline",
    })
  end
end

-- Update markers when diagnostics change
local diag_group = vim.api.nvim_create_augroup("DcDiagInline", { clear = true })
vim.api.nvim_create_autocmd("DiagnosticChanged", {
  group = diag_group,
  callback = update_diag_markers,
})

-- Keep signcolumn on by default
-- Helps to avoid "flickering/shifting" of this column
-- when error / sign appears / dissapears
vim.o.signcolumn = 'yes'

-- Copy Diagnostic window contents
vim.keymap.set('n', '<leader>,', function()
	local line = vim.api.nvim_win_get_cursor(0)[1]
	local diagnostics = vim.diagnostic.get(0, { lnum = line - 1 })

	-- empty the register first
	vim.fn.setreg('+', {}, 'V')

	for _, diagnostic in ipairs(diagnostics) do
	  vim.fn.setreg(
	    '+',
	    vim.fn.getreg('+') .. diagnostic["message"],
	    'V'
	  )
	end

	vim.notify('Copied diagnostics info to the clipboard!')
end, { desc = 'Copy Diagnostic window contents' })

-- Disable LSP log to save memory
vim.lsp.set_log_level("off")
