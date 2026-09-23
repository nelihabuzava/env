" Show a few lines of context around the cursor. Note that this makes the
" text scroll if you mouse-click near the start or end of the window.
set scrolloff=3

" Map Ctrl+Space to Enter/Exit Insert mode
" THIS DOESN'T WORK ON WINDOWS POWERSHELL
nnoremap <C-Space> i
inoremap <C-Space> <Esc>
nnoremap <C-@> i
inoremap <C-@> <Esc>

" Support external clipboard.
" Use only '+' (CLIPBOARD) so that yank, cut, and paste all use the
" same system clipboard. Setting both 'unnamed' and 'unnamedplus' would
" split the registers between '*' (PRIMARY) and '+' (CLIPBOARD).
if !has('win32')
  set clipboard=unnamedplus
else
  set clipboard=unnamed
endif

" Show both relative & usual line numbers
set number relativenumber


" Run Prettier on :w
"augroup Prettier
"  au!
"  au BufWritePost *.tsx,*.ts,*.js,*.jsx,*.css,*.scss silent! execute 'PrettierCli --write ' . expand('%:p') | silent! edit!
"augroup END


" Use ; in Normal mode to add a blank line below current
map ; o<ESC>k

" Show current directory
nnoremap <leader>c :e %:p:h<CR>

