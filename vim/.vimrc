" .vimrc - Plugin-Free Edition
" Author  : github.com/rxxuzi
" License : CC0

" General -----------------------------------------------------------------

set nocompatible
set encoding=utf-8
set fileencoding=utf-8
set fileencodings=utf-8,cp932,euc-jp,latin1
set fileformats=unix,dos,mac
set hidden
set autoread
set nobackup noswapfile nowritebackup
set undofile undodir=~/.vim/undodir
set history=1000
set updatetime=300
set timeoutlen=500
set ttimeoutlen=10
set belloff=all
set clipboard=unnamedplus
set mouse=a
set backspace=indent,eol,start

" Display -----------------------------------------------------------------

set number
set norelativenumber
set cursorline
set showmatch matchtime=2
set scrolloff=8 sidescrolloff=8
set signcolumn=auto
set wrap linebreak breakindent
set showbreak=↪\ 
set display=lastline
set showcmd noshowmode
set termguicolors t_Co=256
set lazyredraw
set synmaxcol=300

" Indentation -------------------------------------------------------------

set tabstop=4 shiftwidth=4 softtabstop=4
set expandtab autoindent smartindent shiftround

filetype plugin indent on

augroup FileTypeIndent
    autocmd!
    autocmd FileType html,css,javascript,json,yaml,vue
        \ setlocal tabstop=2 shiftwidth=2 softtabstop=2
    autocmd FileType python setlocal tabstop=4 shiftwidth=4 softtabstop=4
    autocmd FileType make   setlocal noexpandtab
    autocmd FileType go     setlocal noexpandtab tabstop=4 shiftwidth=4
augroup END

" Search ------------------------------------------------------------------

set incsearch hlsearch
set ignorecase smartcase
set wrapscan

nnoremap <Esc><Esc> :nohlsearch<CR>

" Colors ------------------------------------------------------------------

syntax enable

hi clear
if exists("syntax_on") | syntax reset | endif

" UI
hi Normal       guifg=#FFFFFF guibg=#111111 ctermfg=15  ctermbg=233
hi LineNr       guifg=#777777 guibg=NONE    ctermfg=243 ctermbg=NONE
hi CursorLineNr guifg=#FFD700 guibg=NONE    ctermfg=220 ctermbg=NONE gui=bold cterm=bold
hi CursorLine   guibg=#1A1A1A               ctermbg=234 cterm=NONE
hi Visual       guibg=#264F78               ctermbg=24
hi VertSplit    guifg=#333333 guibg=NONE    ctermfg=236 ctermbg=NONE
hi SignColumn   guibg=NONE                  ctermbg=NONE

" Popup
hi Pmenu        guifg=#C0C0C0 guibg=#1E1E1E ctermfg=250 ctermbg=234
hi PmenuSel     guifg=#FFFFFF guibg=#264F78 ctermfg=15  ctermbg=24  gui=bold cterm=bold
hi PmenuSbar    guibg=#333333               ctermbg=236
hi PmenuThumb   guibg=#666666               ctermbg=240

" Search
hi Search       guifg=#111111 guibg=#FFD700 ctermfg=0 ctermbg=220
hi IncSearch    guifg=#111111 guibg=#FF9E64 ctermfg=0 ctermbg=208

" Syntax
hi Comment      guifg=#6A9955 ctermfg=65  gui=italic cterm=italic
hi String       guifg=#CE9178 ctermfg=173
hi Number       guifg=#B5CEA8 ctermfg=150
hi Keyword      guifg=#569CD6 ctermfg=68  gui=bold cterm=bold
hi Function     guifg=#DCDCAA ctermfg=186
hi Type         guifg=#4EC9B0 ctermfg=79
hi Constant     guifg=#4FC1FF ctermfg=75
hi PreProc      guifg=#C586C0 ctermfg=175
hi Operator     guifg=#D4D4D4 ctermfg=188
hi Special      guifg=#D7BA7D ctermfg=179
hi Error        guifg=#FF0000 guibg=NONE  ctermfg=196
hi Todo         guifg=#FFD700 guibg=NONE  ctermfg=220 gui=bold,underline

" Diff
hi DiffAdd      guifg=NONE guibg=#1E3A1E ctermbg=22
hi DiffChange   guifg=NONE guibg=#2B2B00 ctermbg=58
hi DiffDelete   guifg=#555555 guibg=#3A1E1E ctermfg=240 ctermbg=52
hi DiffText     guifg=NONE guibg=#4A4A00 ctermbg=100 gui=bold

" Folding
hi Folded       guifg=#808080 guibg=#1A1A1A ctermfg=244 ctermbg=234
hi FoldColumn   guifg=#808080 guibg=NONE    ctermfg=244

" Statusline
hi StatusLine   guifg=#FFFFFF guibg=#1E1E3E ctermfg=15  ctermbg=17 gui=bold cterm=bold
hi StatusLineNC guifg=#808080 guibg=#1A1A1A ctermfg=244 ctermbg=234

" Enhanced syntax (filetype-aware, not global) ----------------------------

augroup EnhancedSyntax
    autocmd!
    autocmd FileType c,cpp,java,javascript,typescript,rust,go,php,cs,swift,kotlin
        \ syntax match CustomFunc /\<\h\w*\>\s*(/me=e-1 |
        \ syntax match ClassName /\<[A-Z]\w*\>/ |
        \ hi link CustomFunc Function |
        \ hi link ClassName Type
augroup END

" Status line -------------------------------------------------------------

set laststatus=2

function! CurrentMode()
    let l:m = {
        \ 'n': 'NORMAL', 'i': 'INSERT', 'v': 'VISUAL',
        \ 'V': 'V-LINE', "\<C-v>": 'V-BLOCK',
        \ 'c': 'COMMAND', 'R': 'REPLACE', 't': 'TERMINAL' }
    return get(l:m, mode(), mode())
endfunction

function! GitBranch()
    let l:b = system("git -C " . expand('%:p:h') .
        \ " rev-parse --abbrev-ref HEAD 2>/dev/null | tr -d '\\n'")
    return strlen(l:b) ? ' ' . l:b . ' ' : ''
endfunction

set statusline=\ %{CurrentMode()}\ │\ %{GitBranch()}│\ %f%{&modified?'\ [+]':''}\ %r%h%w
set statusline+=%=\ %Y\ │\ %{&fenc?&fenc:&enc}\ │\ %l:%c\ │\ %p%%\ 

" File explorer (netrw) ---------------------------------------------------

let g:netrw_banner = 0
let g:netrw_liststyle = 3
let g:netrw_browse_split = 4
let g:netrw_winsize = 20
let g:netrw_altv = 1

let g:netrw_is_open = 0
function! ToggleNetrw()
    if g:netrw_is_open
        let i = bufnr("$")
        while (i >= 1)
            if (getbufvar(i, "&filetype") == "netrw")
                silent exe "bwipeout " . i
            endif
            let i -= 1
        endwhile
        let g:netrw_is_open = 0
    else
        let g:netrw_is_open = 1
        silent Lexplore
    endif
endfunction

nnoremap <C-n> :call ToggleNetrw()<CR>

" Completion --------------------------------------------------------------

set completeopt=menuone,noinsert,noselect,popup
set complete+=kspell
set shortmess+=c

inoremap <expr> <Tab>   pumvisible() ? "\<C-n>" : "\<Tab>"
inoremap <expr> <S-Tab> pumvisible() ? "\<C-p>" : "\<S-Tab>"
inoremap <expr> <CR>    pumvisible() ? "\<C-y>" : "\<CR>"

" Auto pairs --------------------------------------------------------------

function! s:AutoClosePair(open, close)
    return getline('.')[col('.') - 1] == a:close
        \ ? "\<Right>" : a:open . a:close . "\<Left>"
endfunction

function! s:SkipClosing(char)
    return getline('.')[col('.') - 1] == a:char
        \ ? "\<Right>" : a:char
endfunction

inoremap <expr> ( <SID>AutoClosePair('(', ')')
inoremap <expr> [ <SID>AutoClosePair('[', ']')
inoremap <expr> { <SID>AutoClosePair('{', '}')
inoremap <expr> " <SID>AutoClosePair('"', '"')
inoremap <expr> ' <SID>AutoClosePair("'", "'")
inoremap <expr> ` <SID>AutoClosePair('`', '`')
inoremap <expr> ) <SID>SkipClosing(')')
inoremap <expr> ] <SID>SkipClosing(']')
inoremap <expr> } <SID>SkipClosing('}')

inoremap <expr> <CR> getline('.')[col('.')-1] =~ '[}\])]'
    \ ? "\<CR>\<CR>\<Up>\<Tab>" : "\<CR>"

" Comment toggle ----------------------------------------------------------

function! ToggleComment() range
    let l:cm = {
        \ 'python': '#', 'bash': '#', 'sh': '#', 'zsh': '#',
        \ 'ruby': '#', 'perl': '#', 'yaml': '#', 'toml': '#',
        \ 'dockerfile': '#', 'make': '#', 'conf': '#',
        \ 'vim': '"',
        \ 'lua': '--', 'haskell': '--', 'sql': '--',
        \ 'c': '//', 'cpp': '//', 'java': '//', 'javascript': '//',
        \ 'typescript': '//', 'rust': '//', 'go': '//', 'php': '//',
        \ 'cs': '//', 'swift': '//', 'kotlin': '//', 'scala': '//' }

    let l:c = get(l:cm, &filetype, '//')
    let l:all = 1
    for l:n in range(a:firstline, a:lastline)
        if getline(l:n) !~ '^\s*' . escape(l:c, '/*')
            let l:all = 0 | break
        endif
    endfor
    for l:n in range(a:firstline, a:lastline)
        let l:line = getline(l:n)
        if l:all
            call setline(l:n, substitute(l:line,
                \ '^\(\s*\)' . escape(l:c, '/*') . '\s\?', '\1', ''))
        else
            call setline(l:n, substitute(l:line,
                \ '^\(\s*\)', '\1' . escape(l:c . ' ', '/'), ''))
        endif
    endfor
endfunction

nnoremap gcc :call ToggleComment()<CR>
vnoremap gc  :call ToggleComment()<CR>

" Key mappings ------------------------------------------------------------

let mapleader = " "
let maplocalleader = ","

" Buffer
nnoremap <Tab>    :bnext<CR>
nnoremap <S-Tab>  :bprev<CR>
nnoremap <leader>q :bdelete<CR>

" Window
nnoremap <leader>v :vsplit<CR>
nnoremap <leader>s :split<CR>
nnoremap <C-h> <C-w>h
nnoremap <C-j> <C-w>j
nnoremap <C-k> <C-w>k
nnoremap <C-l> <C-w>l
nnoremap <C-Up>    :resize +3<CR>
nnoremap <C-Down>  :resize -3<CR>
nnoremap <C-Right> :vertical resize +3<CR>
nnoremap <C-Left>  :vertical resize -3<CR>

" Line movement (Alt+j/k)
nnoremap <A-j> :m .+1<CR>==
nnoremap <A-k> :m .-2<CR>==
inoremap <A-j> <Esc>:m .+1<CR>==gi
inoremap <A-k> <Esc>:m .-2<CR>==gi
vnoremap <A-j> :m '>+1<CR>gv=gv
vnoremap <A-k> :m '<-2<CR>gv=gv

" Indent (keep selection)
vnoremap < <gv
vnoremap > >gv

" Quick save
nnoremap <C-s> :w<CR>
inoremap <C-s> <Esc>:w<CR>a

" Misc
nnoremap <C-a> ggVG
nnoremap Y y$
nnoremap n nzzzv
nnoremap N Nzzzv
nnoremap <C-d> <C-d>zz
nnoremap <C-u> <C-u>zz
nnoremap J mzJ`z
vnoremap p "_dP
set whichwrap+=<,>,[,],h,l

" Folding -----------------------------------------------------------------

set foldmethod=indent
set foldlevel=99 foldlevelstart=99 foldnestmax=10

nnoremap <leader>z za
nnoremap <leader>Z zR

" Git shortcuts -----------------------------------------------------------

nnoremap <leader>gd :!git diff %<CR>
nnoremap <leader>gb :!git blame %<CR>
nnoremap <leader>gl :!git log --oneline --graph --decorate -20<CR>
nnoremap <leader>gs :!git status<CR>
nnoremap <leader>ga :!git add %<CR>

" Terminal ----------------------------------------------------------------

nnoremap <leader>t :below terminal ++rows=12<CR>
tnoremap <Esc> <C-\><C-n>

" Grep --------------------------------------------------------------------

if executable('rg')
    set grepprg=rg\ --vimgrep\ --smart-case
    set grepformat=%f:%l:%c:%m
endif

nnoremap <leader>/ :grep<Space>
nnoremap ]q :cnext<CR>zz
nnoremap [q :cprev<CR>zz
nnoremap <leader>co :copen<CR>
nnoremap <leader>cc :cclose<CR>

" Autocommands ------------------------------------------------------------

augroup General
    autocmd!
    " Restore cursor position
    autocmd BufReadPost *
        \ if line("'\"") > 1 && line("'\"") <= line("$") |
        \     execute "normal! g'\"" | endif
    " Trim trailing whitespace on save
    autocmd BufWritePre * :%s/\s\+$//e
augroup END

if !isdirectory(expand('~/.vim/undodir'))
    call mkdir(expand('~/.vim/undodir'), 'p')
endif

" Snippets ----------------------------------------------------------------

augroup Snippets
    autocmd!
    autocmd FileType html   inoremap <buffer> ,html <!DOCTYPE html><CR><html lang="en"><CR><head><CR><meta charset="UTF-8"><CR><meta name="viewport" content="width=device-width, initial-scale=1.0"><CR><title></title><CR></head><CR><body><CR><CR></body><CR></html><Esc>5k$F<i
    autocmd FileType python inoremap <buffer> ,main if __name__ == "__main__":<CR>
    autocmd FileType sh,bash inoremap <buffer> ,sh #!/usr/bin/env bash<CR>set -euo pipefail<CR><CR>
    autocmd FileType c      inoremap <buffer> ,main #include <stdio.h><CR><CR>int main(int argc, char *argv[]) {<CR><CR>return 0;<CR>}<Esc>2ki<Tab>
augroup END

" Commands ----------------------------------------------------------------

command! Trim    %s/\s\+$//e
command! W       execute 'silent! write !sudo tee % > /dev/null' | edit!
command! Conf    edit $MYVIMRC
command! Reload  source $MYVIMRC | echo ".vimrc reloaded!"
command! DiffOrig vert new | set bt=nofile | r ++edit # | 0d_ |
    \ diffthis | wincmd p | diffthis

" Paste -------------------------------------------------------------------

set pastetoggle=<F2>

if &term =~ 'xterm\|tmux\|alacritty'
    let &t_BE = "\e[?2004h"
    let &t_BD = "\e[?2004l"
    exec "set t_PS=\e[200~ t_PE=\e[201~"
endif

" Theme (set by luka) ----------------------------------------------------

colorscheme akari
