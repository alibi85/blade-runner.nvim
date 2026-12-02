" Generated from lua/blade-runner/palette.lua and lua/blade-runner/light/palette.lua
" by scripts/build.lua — do not edit by hand.
let s:name = get(g:, 'colors_name', '')
if s:name !=# 'blade-runner' && s:name !=# 'blade-runner-light'
  finish
endif

" Built-in syntax/python.vim runs `hi! def link pythonBoolean Function` and
" `hi! def link pythonConstant Function`, overriding colorscheme definitions.
hi! link pythonBoolean NONE
hi! link pythonConstant NONE
if s:name ==# 'blade-runner-light'
  hi pythonBoolean guifg=#756C00 gui=NONE ctermfg=94 cterm=NONE
  hi pythonConstant guifg=#756C00 gui=NONE ctermfg=94 cterm=NONE
else
  hi pythonBoolean guifg=#FEF998 gui=NONE ctermfg=228 cterm=NONE
  hi pythonConstant guifg=#FEF998 gui=NONE ctermfg=228 cterm=NONE
endif
