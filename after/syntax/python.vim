" Generated from lua/blade-runner/palette.lua by scripts/build.lua — do not edit by hand.
if get(g:, 'colors_name', '') !=# 'blade-runner'
  finish
endif

" Built-in syntax/python.vim runs `hi! def link pythonBoolean Function` and
" `hi! def link pythonConstant Function`, overriding colorscheme definitions.
hi! link pythonBoolean NONE
hi! link pythonConstant NONE
hi pythonBoolean guifg=#FEF998 gui=NONE ctermfg=228 cterm=NONE
hi pythonConstant guifg=#FEF998 gui=NONE ctermfg=228 cterm=NONE
