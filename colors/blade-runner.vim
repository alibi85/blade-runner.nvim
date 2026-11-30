" Blade Runner colorscheme for Neovim, MacVim, and Vim 9
" Exact 1:1 palette parity with Blade Runner for Zed (with 256-color cterm fallback)

if has('nvim')
  lua require('blade-runner').load()
  finish
endif

set background=dark
hi clear
if exists('syntax_on')
  syntax reset
endif
let g:colors_name = 'blade-runner'

" Terminal ANSI 0..15 for Vim 9 / MacVim :terminal
let g:terminal_ansi_colors = [
      \ '#3B4658', '#F2245C', '#34BA9A', '#F0B040',
      \ '#3878D0', '#FF2870', '#20C8D0', '#E8EEF5',
      \ '#606D80', '#FF6488', '#72E7CC', '#F8D080',
      \ '#80A8D0', '#FF88B4', '#8CE6F5', '#FFFFFF'
      \ ]

" Core UI
hi Normal         guifg=#E8EEF5 guibg=#141A28 gui=NONE ctermfg=254 ctermbg=234 cterm=NONE
hi NormalNC       guifg=#E8EEF5 guibg=#141A28 gui=NONE ctermfg=254 ctermbg=234 cterm=NONE
hi EndOfBuffer    guifg=#141A28 guibg=#141A28 gui=NONE ctermfg=234 ctermbg=234 cterm=NONE
hi NonText        guifg=#283242 guibg=NONE    gui=NONE ctermfg=236 ctermbg=NONE cterm=NONE
hi Whitespace     guifg=#283242 guibg=NONE    gui=NONE ctermfg=236 ctermbg=NONE cterm=NONE
hi SpecialKey     guifg=#404850 guibg=NONE    gui=NONE ctermfg=238 ctermbg=NONE cterm=NONE
hi Conceal        guifg=#8090A0 guibg=NONE    gui=NONE ctermfg=245 ctermbg=NONE cterm=NONE

hi Cursor         guifg=#141A28 guibg=#FF2870 gui=NONE ctermfg=234 ctermbg=197 cterm=NONE
hi lCursor        guifg=#141A28 guibg=#FF2870 gui=NONE ctermfg=234 ctermbg=197 cterm=NONE
hi CursorIM       guifg=#141A28 guibg=#FF2870 gui=NONE ctermfg=234 ctermbg=197 cterm=NONE
hi CursorLine     guibg=#1B2335 gui=NONE               ctermbg=235 cterm=NONE
hi CursorColumn   guibg=#1B2335 gui=NONE               ctermbg=235 cterm=NONE
hi ColorColumn    guibg=#1B2335 gui=NONE               ctermbg=235 cterm=NONE
hi LineNr         guifg=#404850 guibg=#141A28 gui=NONE ctermfg=238 ctermbg=234 cterm=NONE
hi CursorLineNr   guifg=#F0B040 guibg=#1B2335 gui=NONE ctermfg=215 ctermbg=235 cterm=NONE
hi CursorLineSign guifg=NONE    guibg=#1B2335 gui=NONE ctermfg=NONE ctermbg=235 cterm=NONE
hi CursorLineFold guifg=#F0B040 guibg=#1B2335 gui=NONE ctermfg=215 ctermbg=235 cterm=NONE
hi SignColumn     guifg=#404850 guibg=#141A28 gui=NONE ctermfg=238 ctermbg=234 cterm=NONE
hi FoldColumn     guifg=#404850 guibg=#141A28 gui=NONE ctermfg=238 ctermbg=234 cterm=NONE
hi Folded         guifg=#606870 guibg=#1B2335 gui=italic ctermfg=242 ctermbg=235 cterm=italic

hi Visual         guibg=#16335B gui=NONE               ctermbg=24  cterm=NONE
hi VisualNOS      guibg=#16335B gui=NONE               ctermbg=24  cterm=NONE
hi Search         guifg=#E8EEF5 guibg=#4F422E gui=NONE ctermfg=254 ctermbg=58  cterm=NONE
hi CurSearch      guifg=#141A28 guibg=#F0B040 gui=NONE ctermfg=234 ctermbg=215 cterm=NONE
hi IncSearch      guifg=#141A28 guibg=#FF2870 gui=NONE ctermfg=234 ctermbg=197 cterm=NONE
hi MatchParen     guifg=#FEF998 guibg=#213553 gui=NONE ctermfg=228 ctermbg=24  cterm=NONE

hi StatusLine     guifg=#E8EEF5 guibg=#101520 gui=NONE ctermfg=254 ctermbg=233 cterm=NONE
hi StatusLineNC   guifg=#606870 guibg=#101520 gui=NONE ctermfg=242 ctermbg=233 cterm=NONE
hi StatusLineTerm   guifg=#E8EEF5 guibg=#101520 gui=NONE ctermfg=254 ctermbg=233 cterm=NONE
hi StatusLineTermNC guifg=#606870 guibg=#101520 gui=NONE ctermfg=242 ctermbg=233 cterm=NONE
hi VertSplit      guifg=#242C38 guibg=#141A28 gui=NONE ctermfg=236 ctermbg=234 cterm=NONE
hi TabLine        guifg=#8090A0 guibg=#101520 gui=NONE ctermfg=245 ctermbg=233 cterm=NONE
hi TabLineFill    guifg=#8090A0 guibg=#101520 gui=NONE ctermfg=245 ctermbg=233 cterm=NONE
hi TabLineSel     guifg=#E8EEF5 guibg=#141A28 gui=NONE ctermfg=254 ctermbg=234 cterm=NONE

hi Pmenu          guifg=#E8EEF5 guibg=#101520 gui=NONE ctermfg=254 ctermbg=233 cterm=NONE
hi PmenuSel       guifg=#FFFFFF guibg=#1858A8 gui=NONE ctermfg=231 ctermbg=25  cterm=NONE
hi PmenuSbar      guibg=#101520 gui=NONE               ctermbg=233 cterm=NONE
hi PmenuThumb     guibg=#303840 gui=NONE               ctermbg=237 cterm=NONE
hi WildMenu       guifg=#FFFFFF guibg=#1858A8 gui=NONE ctermfg=231 ctermbg=25  cterm=NONE

hi ErrorMsg       guifg=#FF0040 guibg=NONE    gui=bold ctermfg=197 ctermbg=NONE cterm=bold
hi WarningMsg     guifg=#EB4614 guibg=NONE    gui=NONE ctermfg=202 ctermbg=NONE cterm=NONE
hi ModeMsg        guifg=#72E7CC guibg=NONE    gui=NONE ctermfg=116 ctermbg=NONE cterm=NONE
hi MoreMsg        guifg=#72E7CC guibg=NONE    gui=NONE ctermfg=116 ctermbg=NONE cterm=NONE
hi Question       guifg=#72E7CC guibg=NONE    gui=NONE ctermfg=116 ctermbg=NONE cterm=NONE
hi Directory      guifg=#72E7CC guibg=NONE    gui=NONE ctermfg=116 ctermbg=NONE cterm=NONE
hi Title          guifg=#72E7CC guibg=NONE    gui=bold ctermfg=116 ctermbg=NONE cterm=bold
hi QuickFixLine   guibg=#1B2335 gui=NONE               ctermbg=235 cterm=NONE

" Diffs (pre-composited opaque tints matching Zed diff hunks)
hi DiffAdd        guibg=#16313A gui=NONE               ctermbg=23  cterm=NONE
hi DiffChange     guibg=#302D2B gui=NONE               ctermbg=236 cterm=NONE
hi DiffDelete     guifg=#EE0850 guibg=#34172E gui=NONE ctermfg=197 ctermbg=52  cterm=NONE
hi DiffText       guibg=#174046 gui=NONE               ctermbg=23  cterm=NONE
hi Added          guifg=#20C8B0 guibg=NONE    gui=NONE ctermfg=43  ctermbg=NONE cterm=NONE
hi Changed        guifg=#F0B040 guibg=NONE    gui=NONE ctermfg=215 ctermbg=NONE cterm=NONE
hi Removed        guifg=#EE0850 guibg=NONE    gui=NONE ctermfg=197 ctermbg=NONE cterm=NONE
hi diffAdded      guifg=#72E7CC guibg=#16313A gui=NONE ctermfg=116 ctermbg=23  cterm=NONE
hi diffRemoved    guifg=#FF5266 guibg=#34172E gui=NONE ctermfg=203 ctermbg=52  cterm=NONE
hi diffChanged    guifg=#FFD088 guibg=#302D2B gui=NONE ctermfg=222 ctermbg=236 cterm=NONE
hi diffFile       guifg=#55A2FF guibg=NONE    gui=NONE ctermfg=75  ctermbg=NONE cterm=NONE
hi diffNewFile    guifg=#72E7CC guibg=NONE    gui=NONE ctermfg=116 ctermbg=NONE cterm=NONE
hi diffOldFile    guifg=#FF5266 guibg=NONE    gui=NONE ctermfg=203 ctermbg=NONE cterm=NONE
hi diffLine       guifg=#8090A0 guibg=NONE    gui=NONE ctermfg=245 ctermbg=NONE cterm=NONE
hi diffIndexLine  guifg=#8090A0 guibg=NONE    gui=NONE ctermfg=245 ctermbg=NONE cterm=NONE
hi diffSubname    guifg=#8090A0 guibg=NONE    gui=NONE ctermfg=245 ctermbg=NONE cterm=NONE

" Spell
hi SpellBad       guisp=#FF0040 gui=undercurl          ctermfg=197 cterm=underline
hi SpellCap       guisp=#EB4614 gui=undercurl          ctermfg=202 cterm=underline
hi SpellLocal     guisp=#80A8D0 gui=undercurl          ctermfg=110 cterm=underline
hi SpellRare      guisp=#8090A0 gui=undercurl          ctermfg=245 cterm=underline

" Standard Syntax (crisp Regular weight, matching Zed without glow)
hi Comment        guifg=#606870 guibg=NONE gui=italic  ctermfg=242 ctermbg=NONE cterm=italic
hi Constant       guifg=#E8EEF5 guibg=NONE gui=NONE    ctermfg=254 ctermbg=NONE cterm=NONE
hi String         guifg=#FCEEA8 guibg=NONE gui=NONE    ctermfg=229 ctermbg=NONE cterm=NONE
hi Character      guifg=#FEF998 guibg=NONE gui=NONE    ctermfg=228 ctermbg=NONE cterm=NONE
hi Number         guifg=#FF5266 guibg=NONE gui=NONE    ctermfg=203 ctermbg=NONE cterm=NONE
hi Float          guifg=#FF5266 guibg=NONE gui=NONE    ctermfg=203 ctermbg=NONE cterm=NONE
hi Boolean        guifg=#FEF998 guibg=NONE gui=NONE    ctermfg=228 ctermbg=NONE cterm=NONE

hi Identifier     guifg=#E8EEF5 guibg=NONE gui=NONE    ctermfg=254 ctermbg=NONE cterm=NONE
hi Function       guifg=#72E7CC guibg=NONE gui=NONE    ctermfg=116 ctermbg=NONE cterm=NONE

hi Statement      guifg=#FF83A8 guibg=NONE gui=NONE    ctermfg=211 ctermbg=NONE cterm=NONE
hi Conditional    guifg=#FF83A8 guibg=NONE gui=NONE    ctermfg=211 ctermbg=NONE cterm=NONE
hi Repeat         guifg=#FF83A8 guibg=NONE gui=NONE    ctermfg=211 ctermbg=NONE cterm=NONE
hi Label          guifg=#FFD088 guibg=NONE gui=NONE    ctermfg=222 ctermbg=NONE cterm=NONE
hi Operator       guifg=#55A2FF guibg=NONE gui=NONE    ctermfg=75  ctermbg=NONE cterm=NONE
hi Keyword        guifg=#FF83A8 guibg=NONE gui=NONE    ctermfg=211 ctermbg=NONE cterm=NONE
hi Exception      guifg=#FF83A8 guibg=NONE gui=NONE    ctermfg=211 ctermbg=NONE cterm=NONE

hi PreProc        guifg=#FF83A8 guibg=NONE gui=NONE    ctermfg=211 ctermbg=NONE cterm=NONE
hi Include        guifg=#FF83A8 guibg=NONE gui=NONE    ctermfg=211 ctermbg=NONE cterm=NONE
hi Define         guifg=#FF83A8 guibg=NONE gui=NONE    ctermfg=211 ctermbg=NONE cterm=NONE
hi Macro          guifg=#FF83A8 guibg=NONE gui=NONE    ctermfg=211 ctermbg=NONE cterm=NONE
hi PreCondit      guifg=#FF83A8 guibg=NONE gui=NONE    ctermfg=211 ctermbg=NONE cterm=NONE

hi Type           guifg=#FFD088 guibg=NONE gui=NONE    ctermfg=222 ctermbg=NONE cterm=NONE
hi StorageClass   guifg=#FF83A8 guibg=NONE gui=NONE    ctermfg=211 ctermbg=NONE cterm=NONE
hi Structure      guifg=#FF83A8 guibg=NONE gui=NONE    ctermfg=211 ctermbg=NONE cterm=NONE
hi Typedef        guifg=#FF83A8 guibg=NONE gui=NONE    ctermfg=211 ctermbg=NONE cterm=NONE

hi Special        guifg=#FEF998 guibg=NONE gui=NONE    ctermfg=228 ctermbg=NONE cterm=NONE
hi SpecialChar    guifg=#FEF998 guibg=NONE gui=NONE    ctermfg=228 ctermbg=NONE cterm=NONE
hi Tag            guifg=#72E7CC guibg=NONE gui=NONE    ctermfg=116 ctermbg=NONE cterm=NONE
hi Delimiter      guifg=#8090A0 guibg=NONE gui=NONE    ctermfg=245 ctermbg=NONE cterm=NONE
hi SpecialComment guifg=#606870 guibg=NONE gui=italic  ctermfg=242 ctermbg=NONE cterm=italic
hi Debug          guifg=#FF5266 guibg=NONE gui=NONE    ctermfg=203 ctermbg=NONE cterm=NONE

hi Underlined     guifg=#20C8B0 guibg=NONE gui=underline ctermfg=43 ctermbg=NONE cterm=underline
hi Error          guifg=#FF0040 guibg=NONE gui=NONE    ctermfg=197 ctermbg=NONE cterm=NONE
hi Todo           guifg=#FEF998 guibg=NONE gui=bold    ctermfg=228 ctermbg=NONE cterm=bold

" Shared helper groups
hi brBuiltinType  guifg=#FF876D guibg=NONE gui=NONE    ctermfg=209 ctermbg=NONE cterm=NONE
hi brConstBuiltin guifg=#FEF998 guibg=NONE gui=NONE    ctermfg=228 ctermbg=NONE cterm=NONE
hi brAttribute    guifg=#FEF998 guibg=NONE gui=italic  ctermfg=228 ctermbg=NONE cterm=italic
hi brProperty     guifg=#AEE6FC guibg=NONE gui=NONE    ctermfg=153 ctermbg=NONE cterm=NONE
hi brBrackets     guifg=#55A2FF guibg=NONE gui=NONE    ctermfg=75  ctermbg=NONE cterm=NONE
hi brRegexp       guifg=#FEF998 guibg=#252A30 gui=NONE ctermfg=228 ctermbg=235  cterm=NONE

" Go
hi! link goDeclaration           Keyword
hi! link goDeclType              Keyword
hi! link goStatement             Keyword
hi! link goConditional           Keyword
hi! link goRepeat                Keyword
hi! link goDirective             Keyword
hi! link goPackage               Keyword
hi! link goImport                Keyword
hi! link goType                  brBuiltinType
hi! link goTypeDecl              Keyword
hi! link goTypeName              Type
hi! link goTypeConstructor       Type
hi! link goReceiverType          Type
hi! link goExtraType             Type
hi! link goSignedInts            brBuiltinType
hi! link goUnsignedInts          brBuiltinType
hi! link goFloats                brBuiltinType
hi! link goComplexes             brBuiltinType
hi! link goPredefinedIdentifiers brConstBuiltin
hi! link goBuiltins              brConstBuiltin
hi! link goFunction              Function
hi! link goFunctionCall          Function
hi! link goOperator              Operator
hi! link goPointerOperator       Operator
hi! link goVarArgs               Operator
hi! link goField                 brProperty
hi! link goParen                 brBrackets
hi! link goBlock                 brBrackets

" SQL
hi! link sqlKeyword              Keyword
hi! link sqlStatement            Keyword
hi! link sqlOperator             Keyword
hi! link sqlType                 brBuiltinType
hi! link sqlSpecial              brConstBuiltin
hi! link sqlString               String
hi! link sqlNumber               Number
hi! link sqlComment              Comment

" Markdown
hi markdownH1                   guifg=#72E7CC guibg=#152632 gui=bold          ctermfg=116 ctermbg=23  cterm=bold
hi markdownH2                   guifg=#72E7CC guibg=#152632 gui=bold          ctermfg=116 ctermbg=23  cterm=bold
hi markdownH3                   guifg=#72E7CC guibg=#152632 gui=bold          ctermfg=116 ctermbg=23  cterm=bold
hi markdownH4                   guifg=#72E7CC guibg=#152632 gui=bold          ctermfg=116 ctermbg=23  cterm=bold
hi markdownH5                   guifg=#72E7CC guibg=#152632 gui=bold          ctermfg=116 ctermbg=23  cterm=bold
hi markdownH6                   guifg=#72E7CC guibg=#152632 gui=bold          ctermfg=116 ctermbg=23  cterm=bold
hi! link markdownHeadingRule     markdownH1
hi! link markdownHeadingDelimiter markdownH1
hi markdownBold                 guifg=#FF876D guibg=NONE    gui=bold          ctermfg=209 ctermbg=NONE cterm=bold
hi markdownItalic               guifg=#FF5266 guibg=NONE    gui=italic        ctermfg=203 ctermbg=NONE cterm=italic
hi markdownStrike               guifg=#606870 guibg=NONE    gui=strikethrough ctermfg=242 ctermbg=NONE cterm=NONE
hi markdownCode                 guifg=#FEF998 guibg=#152D37 gui=NONE          ctermfg=228 ctermbg=23   cterm=NONE
hi markdownCodeBlock            guifg=#FCEEA8 guibg=NONE    gui=NONE          ctermfg=229 ctermbg=NONE cterm=NONE
hi markdownCodeDelimiter        guifg=#FEF998 guibg=#152D37 gui=NONE          ctermfg=228 ctermbg=23   cterm=NONE
hi markdownLinkText             guifg=#FF6090 guibg=NONE    gui=NONE          ctermfg=204 ctermbg=NONE cterm=NONE
hi markdownUrl                  guifg=#20C8B0 guibg=NONE    gui=NONE          ctermfg=43  ctermbg=NONE cterm=NONE
hi markdownListMarker           guifg=#72E7CC guibg=NONE    gui=NONE          ctermfg=116 ctermbg=NONE cterm=NONE
hi markdownBlockquote           guifg=#606870 guibg=NONE    gui=italic        ctermfg=242 ctermbg=NONE cterm=italic

" JSON / YAML / TOML
hi jsonKeyword                  guifg=#72E7CC guibg=NONE gui=NONE ctermfg=116 ctermbg=NONE cterm=NONE
hi! link jsonString              String
hi! link jsonNumber              Number
hi! link jsonBoolean             Boolean
hi! link jsonNull                brConstBuiltin
hi yamlBlockMappingKey          guifg=#72E7CC guibg=NONE gui=NONE ctermfg=116 ctermbg=NONE cterm=NONE
hi! link yamlBool                Boolean
hi! link yamlNull                brConstBuiltin
hi tomlKey                      guifg=#72E7CC guibg=NONE gui=NONE ctermfg=116 ctermbg=NONE cterm=NONE
hi tomlTable                    guifg=#FFD088 guibg=NONE gui=NONE ctermfg=222 ctermbg=NONE cterm=NONE

" Python / Rust / TypeScript / HTML / CSS / Lua
hi! link pythonBuiltin           brConstBuiltin
hi! link pythonBoolean           Boolean
hi! link pythonConstant          brConstBuiltin
hi! link pythonNone              brConstBuiltin
hi! link pythonDecorator         brAttribute
hi! link pythonDecoratorName     brAttribute
hi! link rustType                brBuiltinType
hi! link rustTrait               Type
hi! link rustDeriveTrait         Type
hi! link rustModPath             Type
hi! link rustLifetime            Function
hi! link rustMacro               Function
hi! link rustAttribute           brAttribute
hi! link rustDerive              brAttribute
hi! link typescriptPredefinedType brBuiltinType
hi! link typescriptInterfaceName Type
hi! link typescriptTypeReference Type
hi! link typescriptAliasDeclaration Type
hi! link typescriptClassName     Type
hi! link typescriptFuncName      Function
hi! link typescriptCall          Function
hi! link typescriptMember        brProperty
hi! link typescriptProp          brProperty
hi! link typescriptGlobal        Identifier
hi! link typescriptGlobalMethod  Function
hi! link typescriptBraces        brBrackets
hi! link typescriptParens        brBrackets
hi! link typescriptRegexpString  brRegexp
hi! link htmlTagName             Tag
hi! link htmlSpecialTagName      Tag
hi! link htmlArg                 brProperty
hi! link cssClassName            Type
hi! link cssIdentifier           Function
hi! link cssProp                 brProperty
hi! link cssPseudoClassId        brAttribute
hi! link luaFunction             Keyword

" Vim's built-in syntax/python.vim runs `hi! def link pythonBoolean Function`
" and `hi! def link pythonConstant Function`, overriding colorscheme links.
" Re-apply Blade Runner's constant yellow after Python syntax loads and clean
" up the augroup automatically if the user switches to another colorscheme.
augroup BladeRunnerVimLifecycle
  autocmd!
  autocmd Syntax,FileType python hi! link pythonBoolean Boolean | hi! link pythonConstant brConstBuiltin
  autocmd ColorScheme * if get(g:, 'colors_name', '') !=# 'blade-runner' | autocmd! BladeRunnerVimLifecycle | endif
augroup END
