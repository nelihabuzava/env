-- Set Color Theme (Scheme)
vim.api.nvim_set_option_value("background", "light", {})
vim.cmd("colorscheme edge")
-- Tone down diagnostic visuals to be subtle and natural
-- Virtual text symbols (small inline glyphs):
vim.api.nvim_set_hl(0, "DiagnosticVirtualTextError", { fg = "#B07070" })
vim.api.nvim_set_hl(0, "DiagnosticVirtualTextWarn",  { fg = "#C8A030" })
vim.api.nvim_set_hl(0, "DiagnosticVirtualTextInfo",  { fg = "#608070" })
vim.api.nvim_set_hl(0, "DiagnosticVirtualTextHint",  { fg = "#608070" })
-- Underline: just a subtle line, no background
vim.api.nvim_set_hl(0, "DiagnosticUnderlineError", { undercurl = true, sp = "#C08080" })
vim.api.nvim_set_hl(0, "DiagnosticUnderlineWarn",  { undercurl = true, sp = "#C8A030" })
vim.api.nvim_set_hl(0, "DiagnosticUnderlineInfo",  { undercurl = true, sp = "#608070" })
vim.api.nvim_set_hl(0, "DiagnosticUnderlineHint",  { undercurl = true, sp = "#608070" })

-- Sets how neovim will display certain whitespace characters in the editor.
vim.o.list = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }

-- Show which line your cursor is on (highlight)
vim.o.cursorline = true

-- Custom colors for gitsigns highlight groups
-- Sign column (gutter) colors
vim.api.nvim_set_hl(0, "GitSignsAdd", { fg = "#48A111", bg = "NONE" })
vim.api.nvim_set_hl(0, "GitSignsChange", { fg = "#F2B50B", bg = "NONE" })
vim.api.nvim_set_hl(0, "GitSignsDelete", { fg = "#C40C0C", bg = "NONE" })
-- Line highlights for git diffs (used when gitsigns linehl=true)
-- Override gitsigns' auto-derive which falls back to built-in Diff* groups
vim.api.nvim_set_hl(0, "GitSignsAddLn", { bg = "#d8f0d8" })
vim.api.nvim_set_hl(0, "GitSignsChangeLn", { bg = "#f5f0c8" })

-- Change cursor colors
vim.opt.guicursor = {
  "n:block-NormalCursor",
  "i:ver25-iCursor",
  "v:block-NormalCursor",
}
vim.cmd("highlight NormalCursor guifg=NONE guibg=#314E63 gui=NONE")
vim.cmd("highlight iCursor guifg=NONE guibg=#000000 gui=NONE") -- Insert mode

-- DAP status component for lualine
local dap_status = {
	function()
		local dap = require('dap')
		local s = dap.session()
		if not s then
			return ' DAP'
		end
		local sessions = dap.sessions()
		local count = 0
		for _, _ in pairs(sessions) do
			count = count + 1
		end
		local label = ' '
		if s.stopped_thread_id then
			label = label .. '⏸'
		else
			label = label .. ''
		end
		if count > 1 then
			label = label .. ' (' .. count .. ')'
		end
		return label
	end,
	color = function()
		local dap = require('dap')
		local s = dap.session()
		if not s then
			return { fg = '#888888' }
		end
		if s.stopped_thread_id then
			return { fg = '#dca54c' }
		end
		return { fg = '#48a111' }
	end,
}

-- Lua Line
require('lualine').setup({
	options = {
		theme = 'ayu_light',
		globalstatus = true,
	},
	sections = {
		lualine_a = {'mode'},
		lualine_b = {'branch', 'diff', 'diagnostics'},
		lualine_c = {
			{
				'filename',
				path = 1
			}
		},
		lualine_x = {
			'lsp_status',
			dap_status,
		},
		lualine_y = {'progress'},
		lualine_z = {'location'}
	}

})

-- Add borders to LSP windows
vim.api.nvim_set_hl(0, "LspFloatNormal", { bg = "#e3e3e3", fg = "#444444" })
vim.api.nvim_set_hl(0, "LspFloatBorder", { bg = "#e3e3e3", fg = "#444444" })
local float_options = {
  border = "rounded",
  winhighlight = "Normal:LspFloatNormal,FloatBorder:LspFloatBorder",
}
vim.diagnostic.config({
  float = float_options,
})
-- This overrides any hidden defaults or handler rewrites from plugins
vim.keymap.set("n", "K", function()
  vim.lsp.buf.hover(float_options)
end, { desc = "LSP Hover Documentation" })

vim.keymap.set("n", "<C-k>", function()
  vim.lsp.buf.signature_help(float_options)
end, { desc = "LSP Signature Help" })

-- Change autocompletion Ghost Text style
vim.api.nvim_set_hl(0, "BlinkCmpGhostText", { fg = "#6272A4", italic = true })

-- Make gap between panels a bit wider for visual distinction
vim.opt.numberwidth = 4

require'shade'.setup({
  overlay_opacity = 20,
  opacity_step = 1,
})

-- Re-apply custom gitsigns line highlights after any colorscheme change
-- (gitsigns re-derives its highlights on ColorScheme, overriding our values)
vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("CustomGitSignsHighlights", { clear = true }),
  callback = function()
    vim.api.nvim_set_hl(0, "GitSignsAddLn", { bg = "#d8f0d8" })
    vim.api.nvim_set_hl(0, "GitSignsChangeLn", { bg = "#f5f0c8" })
  end,
})
