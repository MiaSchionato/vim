" **************
" Basic config
" **************
set number
set relativenumber

filetype plugin indent on
set expandtab
set smartindent
set shiftwidth=4
set tabstop=4
set softtabstop=4

set ttimeout
set ttimeoutlen=10
set backspace=indent,eol,start

set laststatus=0
set ruler
set rulerformat=%50(%{PureStatusLine()}%)

syntax on

let $FZF_DEFAULT_COMMAND = 'fd --type f --hidden --exclude .git'

" **********
" Keybinds
" **********
let mapleader = ' '

" Jumps
nnoremap <leader>jo <C-o> 
nnoremap <leader>ji <C-i> 

" Helix goto first/last char in the line and redo
noremap gl $
noremap gh _
noremap U <C-r>

" explorer and fzf
nnoremap <leader>ee :Ex<CR> 
nnoremap <leader>ff :Files<CR>
nnoremap <leader>fo :History<CR>
nnoremap <leader>fb :Buffers<CR>
nnoremap <leader>fh :Helptags<CR>
nnoremap <leader>fj :Jumps<CR>
nnoremap <leader>fg :RG<CR>
xnoremap <leader>fg "zy:Rg <C-r>=trim(@z)<CR><CR>

" tabs
nnoremap <leader>wn :tabnew<CR>
nnoremap <leader>wl :tabNext<CR>
nnoremap <leader>wh :tabprevious<CR>
nnoremap <leader>wq :tabclose<CR>
nnoremap <leader>wo :tabonly<CR>

" windows / splits
nnoremap <leader>sn :split<CR>
nnoremap <leader>sv :vsplit<CR>
nnoremap <leader>sq :close<CR>
nnoremap <leader>so :only<CR>
nnoremap <leader>sh :wincmd h<CR>
nnoremap <leader>sj :wincmd j<CR>
nnoremap <leader>sk :wincmd k<CR>
nnoremap <leader>sl :wincmd l<CR>

" **********
" Plugins
" **********
" A little function to manage plugins because I like having control
" Havely inspired by tonybtw.com's vimrc
let s:plugin_dir = expand('~/.config/vim/pack/plugins/start')
function! s:ensure(repo)
  let name = split(a:repo, '/')[-1]
  let path = s:plugin_dir . '/' . name

  if !isdirectory(path)
    call mkdir(s:plugin_dir, 'p')
    execute '!git clone --depth=1 https://github.com/' . a:repo . ' ' . shellescape(path)
  endif
endfunction


call s:ensure('junegunn/fzf')
call s:ensure('junegunn/fzf.vim')
call s:ensure('MiaSchionato/ethereal.vim')
call s:ensure('MiaSchionato/statusline.vim')

packloadall
colorscheme ethereal
