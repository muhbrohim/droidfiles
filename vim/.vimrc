" ===========================================================================
" ~/.vimrc -- Termux vim config
" Symlinked from $DROIDFILES/vim/.vimrc by install.sh.
" Zero plugin dependencies. Works with the tiny Termux vim build.
" ===========================================================================

" --- General ----------------------------------------------------------------
set nocompatible
filetype plugin indent on
syntax on

set encoding=utf-8
set fileencoding=utf-8
set hidden                  " allow switching buffers without saving
set mouse=a                 " mouse works in Termux too
set scrolloff=5
set sidescrolloff=8
set updatetime=300
set timeoutlen=500
set ttimeoutlen=10
set backspace=indent,eol,start
set history=1000
set undolevels=1000
set autoread

" Use system clipboard if vim was built with +clipboard.
if has('clipboard')
    set clipboard=unnamedplus
endif

" --- UI ---------------------------------------------------------------------
set number
set relativenumber
set cursorline
set ruler
set showcmd
set showmatch
set wildmenu
set wildmode=longest:full,full
set laststatus=2
set signcolumn=auto
if has('termguicolors')
    set termguicolors
endif
try
    colorscheme habamax
catch
    colorscheme desert
endtry

" --- Search -----------------------------------------------------------------
set ignorecase
set smartcase
set incsearch
set hlsearch

" --- Indent -----------------------------------------------------------------
set expandtab
set tabstop=4
set shiftwidth=4
set softtabstop=4
set autoindent
set smartindent

" --- Backups (off; we have git) --------------------------------------------
set nobackup
set nowritebackup
set noswapfile

" --- Leader -----------------------------------------------------------------
let mapleader = " "

" --- General mappings -------------------------------------------------------
" jk as Esc
inoremap jk <Esc>

" File actions
nnoremap <leader>w :w<CR>
nnoremap <leader>q :q<CR>
nnoremap <leader>x :x<CR>

" Clear search highlight
nnoremap <silent> <leader><space> :nohlsearch<CR>

" Buffer nav (matches vscode / ideavim config)
nnoremap <S-h> :bprevious<CR>
nnoremap <S-l> :bnext<CR>
nnoremap <leader>bd :bdelete<CR>

" Split navigation
nnoremap <C-h> <C-w>h
nnoremap <C-j> <C-w>j
nnoremap <C-k> <C-w>k
nnoremap <C-l> <C-w>l

" Split create
nnoremap <leader>v :vsplit<CR>
nnoremap <leader>s :split<CR>

" Move lines
nnoremap <A-j> :m +1<CR>==
nnoremap <A-k> :m -2<CR>==
inoremap <A-j> <Esc>:m +1<CR>==gi
inoremap <A-k> <Esc>:m -2<CR>==gi
vnoremap <A-j> :m '>+1<CR>gv=gv
vnoremap <A-k> :m '<-2<CR>gv=gv

" Clipboard
vnoremap <leader>y "+y
nnoremap <leader>y "+yy
nnoremap <leader>p "+p
nnoremap <leader>P "+P
vnoremap <leader>p "+p
vnoremap <leader>P "+P

" Scrolling
nnoremap <leader>D <C-d>
nnoremap <leader>u <C-u>

" Stay in visual mode while indenting
vnoremap < <gv
vnoremap > >gv

" Quick-open netrw (built-in file explorer)
nnoremap <leader>e :Explore<CR>

" --- Filetype tweaks --------------------------------------------------------
augroup droidfiles_ft
    autocmd!
    autocmd FileType yaml,html,css,javascript,json setlocal ts=2 sw=2 sts=2
    autocmd FileType make setlocal noexpandtab
    autocmd FileType gitcommit setlocal spell textwidth=72
    " Trim trailing whitespace on save for code files.
    autocmd BufWritePre *.sh,*.py,*.lua,*.vim,*.md
        \ let _save_pos = winsaveview() |
        \ keeppatterns %s/\s\+$//e |
        \ call winrestview(_save_pos)
augroup END

" --- netrw (built-in) -------------------------------------------------------
let g:netrw_banner    = 0
let g:netrw_liststyle = 3
let g:netrw_winsize   = 25

" --- Per-machine private overrides (not tracked) ---------------------------
if filereadable(expand('~/.vimrc.local'))
    source ~/.vimrc.local
endif
