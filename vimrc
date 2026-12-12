" **************
" Basic config
" **************
set number
set relativenumber

" Detect filetype and load its built-in ftplugin + indent rules
filetype plugin indent on
set expandtab           " Insert spaces instead of literal <Tab> characters
set smartindent
set shiftwidth=4        " Spaces per >> / << / auto-indent step
set tabstop=4           " Visual width of a literal <Tab>
set softtabstop=4       " Spaces inserted/deleted by <Tab>/<BS> in Insert mode

" Fix ESC delay in terminal (especially closing fzf): wait only 10ms for
" terminal key codes instead of falling back to timeoutlen (1000ms)
set ttimeout
set ttimeoutlen=10

" Allow <BS> in Insert mode to delete auto-indent, line breaks (eol), and text
" written before entering Insert mode (start)
set backspace=indent,eol,start

set incsearch           " Highlight matches live while typing /, ?, or :s/
set hlsearch            " Keep search matches highlighted until :nohlsearch
set ignorecase          " Case-insensitive search...
set smartcase           " ...unless the pattern has an uppercase letter
set updatetime=500      " Idle time (ms) before CursorHold (used by nohlsearch)
set hidden              " Allow switching buffers without saving first
set splitright          " Open vertical splits to the right
set splitbelow          " Open horizontal splits below
syntax on

" Environment variable passed to child processes (tells fzf to use fd)
let $FZF_DEFAULT_COMMAND = 'fd --type f --hidden --exclude .git'

" Terminal cursor shape per mode (DECSCUSR escape sequences via &t_* options):
"   &t_SI = Start Insert, &t_SR = Start Replace, &t_EI = End Insert (Normal)
"   6 = steady bar (5 blinking), 4 = steady underline (3), 2 = steady block (1)
let &t_SI = "\e[6 q"
let &t_SR = "\e[4 q"
let &t_EI = "\e[2 q"

" Function to map <esc> to exit either insert-mode inside fish or exit
" terminal mode inside vim based on fish_bind_mode variable and the signal
" that watcher function gives us
function! Tapi_UpdateMode(bufnum, arglist)
    let l:mode = a:arglist[0]
    if l:mode ==# 'default'
        tnoremap <buffer> <Esc> <C-\><C-n>
    else
        silent! tunmap <buffer> <Esc>
    endif
endfunction


" **********
" Keybinds
" **********
let mapleader = ' '

" Jumps
nnoremap <leader>jo <C-o>
nnoremap <leader>ji <C-i>

" Some Helix-style motion
noremap gl $
noremap gh _
nnoremap U <C-r>


" Custom text objects (x = Visual, o = Operator-pending, e.g. dip, cas, ci.)
for [s:lhs, s:rhs] in [
      \ ['is', 'i['], ['as', 'a['],
      \ ['ic', 'i{'], ['ac', 'a{'],
      \ ['ip', 'i('], ['ap', 'a('],
      \ ['i.', 'is'], ['a.', 'as'],
      \ ]
  execute 'xnoremap ' . s:lhs . ' ' . s:rhs
  execute 'onoremap ' . s:lhs . ' ' . s:rhs
endfor

" Smart quotes (iq / aq): picks " or ' if cursor is inside one, else the next
" quote on the line (same logic as Neovim's smartQuote)
function! s:smart_quote() abort
  let l:line = getline('.')
  let l:col = col('.')
  let l:before = l:line[:l:col - 1]
  if count(l:before, '"') % 2 == 1 | return '"' | endif
  if count(l:before, "'") % 2 == 1 | return "'" | endif
  let l:after = l:line[l:col:]
  let l:d = stridx(l:after, '"')
  let l:s = stridx(l:after, "'")
  return (l:s != -1 && (l:d == -1 || l:s < l:d)) ? "'" : '"'
endfunction
xnoremap <expr> iq 'i' . s:smart_quote()
onoremap <expr> iq 'i' . s:smart_quote()
xnoremap <expr> aq 'a' . s:smart_quote()
onoremap <expr> aq 'a' . s:smart_quote()

" Explorer and fzf (vinegar opens current file's dir with cursor on the file)
nnoremap <leader>ee :Ex<CR>
nmap <leader>eo -
nnoremap <leader>ff :Files<CR>
nnoremap <leader>fo :History<CR>
nnoremap <leader>fb :Buffers<CR>
nnoremap <leader>fh :Helptags<CR>
nnoremap <leader>fj :Jumps<CR>
nnoremap <leader>fg :RG<CR>
" Visual grep: yank selection into register z ("zy), then evaluate trim(@z)
" via <C-r>=...<CR> to strip trailing newlines (^M) before running :Rg
xnoremap <leader>fg "zy:Rg <C-r>=trim(@z)<CR><CR>

" Tabs
nnoremap <leader>wn :tabnew<CR>
nnoremap <leader>wl :tabNext<CR>
nnoremap <leader>wh :tabprevious<CR>
nnoremap <leader>wq :tabclose<CR>
nnoremap <leader>wo :tabonly<CR>

" Windows / splits
nnoremap <leader>sn :split<CR>
nnoremap <leader>sv :vsplit<CR>
nnoremap <leader>sq :close<CR>
nnoremap <leader>so :only<CR>
nnoremap <leader>sh :wincmd h<CR>
nnoremap <leader>sj :wincmd j<CR>
nnoremap <leader>sk :wincmd k<CR>
nnoremap <leader>sl :wincmd l<CR>

" move lines in normal-mode
nnoremap <Up> "zddkP
nnoremap <Down> "zddp

" Oil-style navigation inside netrw / vim-vinegar (H parent, L open, q close, R refresh)
augroup PureNetrwKeys
  autocmd!
  autocmd FileType netrw nmap <buffer> H -
  autocmd FileType netrw nmap <buffer> L <CR>
  autocmd FileType netrw nmap <buffer> R <C-l>
  autocmd FileType netrw nnoremap <buffer> <silent> q :bd<CR>
augroup END

" Git (tpope/vim-fugitive + MiaSchionato/git.vim + fzf.vim :Commits)
" <leader>gd is mapped by git.vim (:GitDiffToggle) for inline diff
nnoremap <leader>gs :Git<CR>
nnoremap <leader>gD :Gdiffsplit<CR>
nnoremap <leader>gc :Git commit<CR>
nnoremap <leader>gp :Git push<CR>
nnoremap <leader>gP :Git pull<CR>
nnoremap <leader>gb :Git blame<CR>
nnoremap <leader>gl :Commits<CR>
nnoremap <leader>ga :Gwrite<CR>
nnoremap <leader>gr :Gread<CR>

" Toggles
nnoremap <leader>ts :StatuslineToggle<cr>

" LSP (yegappan/lsp) — same keymaps as Neovim (avoiding gl which is Helix EOL)
nnoremap gd :LspGotoDefinition<CR>
nnoremap gr :LspShowReferences<CR>
nnoremap K  :LspHover<CR>
nnoremap <leader>La :LspCodeAction<CR>
nnoremap <leader>Lr :LspRename<CR>
nnoremap <leader>Ls :LspSymbolSearch<CR>
nnoremap <leader>dd :LspDiag current<CR>
nnoremap [d :LspDiag prev \| LspDiag current<CR>
nnoremap ]d :LspDiag next \| LspDiag current<CR>
inoremap <silent> <C-Space> <C-x><C-o>

" Border and highlight for completion info popups (matches LSP floating windows)
set completepopup=border:on,highlight:NormalFloat

" Completion menu navigation: Tab / Shift-Tab cycle suggestions when open;
" Enter confirms only if an item was selected, otherwise inserts a newline
inoremap <expr> <Tab>   pumvisible() ? "\<C-n>" : "\<Tab>"
inoremap <expr> <S-Tab> pumvisible() ? "\<C-p>" : "\<S-Tab>"
inoremap <expr> <CR>    pumvisible() && complete_info(['selected']).selected != -1 ? "\<C-y>" : "\<CR>"


" **********
" Plugins
" **********
" Minimal auto-cloner into Vim's native pack/*/start/ directory
" Heavily inspired by tonybtw.com's vimrc

if filereadable(expand('~/.config/vim/vimrc'))
    let s:plugin_dir = expand('~/.config/vim/pack/plugins/start')
else 
    let s:plugin_dir = expand('~/.vim/pack/plugins/start')
endif

function! s:ensure(repo)
  " Take the repo name after '/' (e.g. 'junegunn/fzf' -> 'fzf')
  let name = split(a:repo, '/')[-1]
  let path = s:plugin_dir . '/' . name

  if !isdirectory(path)
    call mkdir(s:plugin_dir, 'p')
    execute '!git clone --depth=1 https://github.com/' . a:repo . ' ' . shellescape(path)
  endif
endfunction

" Built-in Vim 9.1 plugins
silent! packadd comment
silent! packadd nohlsearch
silent! packadd matchit
silent! packadd editexisting
" silent! packadd helptoc

" third-party plugins
call s:ensure('junegunn/fzf')
call s:ensure('junegunn/fzf.vim')
call s:ensure('MiaSchionato/ethereal.vim')
call s:ensure('MiaSchionato/statusline.vim')
call s:ensure('MiaSchionato/surround.vim')
call s:ensure('MiaSchionato/gitdiff.vim')
call s:ensure('yegappan/lsp')
call s:ensure('tpope/vim-fugitive')
call s:ensure('tpope/vim-vinegar')

" LSP setup (yegappan/lsp): only registers servers actually installed on PATH
let s:lsp_opts = #{
      \ autoComplete: v:true,
      \ omniComplete: v:true,
      \ autoHighlightDiags: v:true,
      \ popupBorder: v:true,
      \ popupBorderChars: ['─', '│', '─', '│', '╭', '╮', '╯', '╰'],
      \ popupBorderHighlight: 'FloatBorder',
      \ popupHighlight: 'NormalFloat',
      \ diagSignErrorText: '✘',
      \ diagSignWarningText: '▲',
      \ diagSignInfoText: '»',
      \ diagSignHintText: '⚑',
      \ }

let s:lsp_candidates = [
      \ #{ name: 'gopls',          filetype: ['go'],         path: 'gopls',                args: [] },
      \ #{ name: 'clangd',         filetype: ['c', 'cpp'],   path: 'clangd',               args: [] },
      \ #{ name: 'lua-ls',         filetype: ['lua'],        path: 'lua-language-server',  args: [] },
      \ #{ name: 'pyright',        filetype: ['python'],     path: 'pyright-langserver',   args: ['--stdio'] },
      \ #{ name: 'bashls',         filetype: ['sh', 'bash'], path: 'bash-language-server', args: ['start'] },
      \ #{ name: 'rust-analyzer',  filetype: ['rust'],       path: 'rust-analyzer',        args: [] },
      \ #{ name: 'csharp-ls',      filetype: ['cs'],         path: 'csharp-ls',            args: [] },
      \ #{ name: 'markdown-oxide', filetype: ['markdown'],   path: 'markdown-oxide',       args: [] },
      \ ]

augroup PureVimLsp
  autocmd!
  autocmd User LspSetup call LspOptionsSet(s:lsp_opts)
  autocmd User LspSetup call LspAddServer(filter(copy(s:lsp_candidates), {_, s -> executable(s.path)}))
augroup END

" Load pack/*/start/* now (normally Vim loads them *after* vimrc finishes),
" so :colorscheme ethereal is already available on the very next line
packloadall
colorscheme ethereal
