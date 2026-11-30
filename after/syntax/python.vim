if get(g:, 'colors_name', '') !=# 'blade-runner'
  finish
endif

" Vim's built-in syntax/python.vim runs `hi! def link pythonBoolean Function`
" and `hi! def link pythonConstant Function`, overriding colorscheme links.
if has('nvim')
  hi pythonBoolean  guifg=#FEF998 ctermfg=228
  hi pythonConstant guifg=#FEF998 ctermfg=228
else
  hi! link pythonBoolean  Boolean
  hi! link pythonConstant brConstBuiltin
endif
