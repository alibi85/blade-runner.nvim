" Blade Runner colorscheme for Neovim, MacVim, and Vim 9
" Exact 1:1 palette parity with Blade Runner for Zed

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
hi Normal         guifg=#E8EEF5 guibg=#141A28 gui=NONE
hi NormalNC       guifg=#E8EEF5 guibg=#141A28 gui=NONE
hi EndOfBuffer    guifg=#141A28 guibg=#141A28 gui=NONE
hi NonText        guifg=#283242 guibg=NONE    gui=NONE
hi Whitespace     guifg=#283242 guibg=NONE    gui=NONE
hi SpecialKey     guifg=#404850 guibg=NONE    gui=NONE
hi Conceal        guifg=#8090A0 guibg=NONE    gui=NONE

hi Cursor         guifg=#141A28 guibg=#FF2870 gui=NONE
hi lCursor        guifg=#141A28 guibg=#FF2870 gui=NONE
hi CursorIM       guifg=#141A28 guibg=#FF2870 gui=NONE
hi CursorLine     guibg=#1B2335 gui=NONE
hi CursorColumn   guibg=#1B2335 gui=NONE
hi ColorColumn    guibg=#1B2335 gui=NONE
hi LineNr         guifg=#404850 guibg=#141A28 gui=NONE
hi CursorLineNr   guifg=#F0B040 guibg=#1B2335 gui=NONE
hi SignColumn     guifg=#404850 guibg=#141A28 gui=NONE
hi FoldColumn     guifg=#404850 guibg=#141A28 gui=NONE
hi Folded         guifg=#606870 guibg=#1B2335 gui=italic

hi Visual         guibg=#16335B gui=NONE
hi VisualNOS      guibg=#16335B gui=NONE
hi Search         guifg=#E8EEF5 guibg=#4F422E gui=NONE
hi CurSearch      guifg=#141A28 guibg=#F0B040 gui=NONE
hi IncSearch      guifg=#141A28 guibg=#FF2870 gui=NONE
hi MatchParen     guifg=#FEF998 guibg=#213553 gui=NONE

hi StatusLine     guifg=#E8EEF5 guibg=#101520 gui=NONE
hi StatusLineNC   guifg=#606870 guibg=#101520 gui=NONE
hi VertSplit      guifg=#242C38 guibg=#141A28 gui=NONE
hi TabLine        guifg=#8090A0 guibg=#101520 gui=NONE
hi TabLineFill    guifg=#8090A0 guibg=#101520 gui=NONE
hi TabLineSel     guifg=#E8EEF5 guibg=#141A28 gui=NONE

hi Pmenu          guifg=#E8EEF5 guibg=#101520 gui=NONE
hi PmenuSel       guifg=#FFFFFF guibg=#1858A8 gui=NONE
hi PmenuSbar      guibg=#101520 gui=NONE
hi PmenuThumb     guibg=#303840 gui=NONE
hi WildMenu       guifg=#FFFFFF guibg=#1858A8 gui=NONE

hi ErrorMsg       guifg=#FF0040 guibg=NONE    gui=bold
hi WarningMsg     guifg=#EB4614 guibg=NONE    gui=NONE
hi ModeMsg        guifg=#72E7CC guibg=NONE    gui=NONE
hi MoreMsg        guifg=#72E7CC guibg=NONE    gui=NONE
hi Question       guifg=#72E7CC guibg=NONE    gui=NONE
hi Directory      guifg=#72E7CC guibg=NONE    gui=NONE
hi Title          guifg=#72E7CC guibg=NONE    gui=bold
hi QuickFixLine   guibg=#1B2335 gui=NONE

" Diffs (pre-composited opaque tints matching Zed diff hunks)
hi DiffAdd        guibg=#16313A gui=NONE
hi DiffChange     guibg=#302D2B gui=NONE
hi DiffDelete     guifg=#EE0850 guibg=#34172E gui=NONE
hi DiffText       guibg=#174046 gui=NONE
hi diffAdded      guifg=#72E7CC guibg=#16313A gui=NONE
hi diffRemoved    guifg=#FF5266 guibg=#34172E gui=NONE
hi diffChanged    guifg=#FFD088 guibg=#302D2B gui=NONE
hi diffFile       guifg=#55A2FF guibg=NONE    gui=NONE
hi diffNewFile    guifg=#72E7CC guibg=NONE    gui=NONE
hi diffOldFile    guifg=#FF5266 guibg=NONE    gui=NONE
hi diffLine       guifg=#8090A0 guibg=NONE    gui=NONE

" Spell
hi SpellBad       guisp=#FF0040 gui=undercurl
hi SpellCap       guisp=#EB4614 gui=undercurl
hi SpellLocal     guisp=#80A8D0 gui=undercurl
hi SpellRare      guisp=#8090A0 gui=undercurl

" Standard Syntax (crisp Regular weight, matching Zed without glow)
hi Comment        guifg=#606870 guibg=NONE gui=italic
hi Constant       guifg=#E8EEF5 guibg=NONE gui=NONE
hi String         guifg=#FCEEA8 guibg=NONE gui=NONE
hi Character      guifg=#FEF998 guibg=NONE gui=NONE
hi Number         guifg=#FF5266 guibg=NONE gui=NONE
hi Float          guifg=#FF5266 guibg=NONE gui=NONE
hi Boolean        guifg=#FEF998 guibg=NONE gui=NONE

hi Identifier     guifg=#E8EEF5 guibg=NONE gui=NONE
hi Function       guifg=#72E7CC guibg=NONE gui=NONE

hi Statement      guifg=#FF83A8 guibg=NONE gui=NONE
hi Conditional    guifg=#FF83A8 guibg=NONE gui=NONE
hi Repeat         guifg=#FF83A8 guibg=NONE gui=NONE
hi Label          guifg=#FFD088 guibg=NONE gui=NONE
hi Operator       guifg=#55A2FF guibg=NONE gui=NONE
hi Keyword        guifg=#FF83A8 guibg=NONE gui=NONE
hi Exception      guifg=#FF83A8 guibg=NONE gui=NONE

hi PreProc        guifg=#FF83A8 guibg=NONE gui=NONE
hi Include        guifg=#FF83A8 guibg=NONE gui=NONE
hi Define         guifg=#FF83A8 guibg=NONE gui=NONE
hi Macro          guifg=#FF83A8 guibg=NONE gui=NONE
hi PreCondit      guifg=#FF83A8 guibg=NONE gui=NONE

hi Type           guifg=#FFD088 guibg=NONE gui=NONE
hi StorageClass   guifg=#FF83A8 guibg=NONE gui=NONE
hi Structure      guifg=#FF83A8 guibg=NONE gui=NONE
hi Typedef        guifg=#FF83A8 guibg=NONE gui=NONE

hi Special        guifg=#FEF998 guibg=NONE gui=NONE
hi SpecialChar    guifg=#FEF998 guibg=NONE gui=NONE
hi Tag            guifg=#72E7CC guibg=NONE gui=NONE
hi Delimiter      guifg=#8090A0 guibg=NONE gui=NONE
hi SpecialComment guifg=#606870 guibg=NONE gui=italic
hi Debug          guifg=#FF5266 guibg=NONE gui=NONE

hi Underlined     guifg=#20C8B0 guibg=NONE gui=underline
hi Error          guifg=#FF0040 guibg=NONE gui=NONE
hi Todo           guifg=#FEF998 guibg=NONE gui=bold

" Go
hi! link goDeclaration           Keyword
hi! link goDeclType              Keyword
hi! link goStatement             Keyword
hi! link goConditional           Keyword
hi! link goRepeat                Keyword
hi! link goDirective             Keyword
hi! link goPackage               Keyword
hi! link goImport                Keyword
hi! link goType                 goBuiltinsType
hi! link goTypeDecl             Keyword
hi! link goTypeName             Type
hi! link goTypeConstructor      Type
hi! link goReceiverType         Type
hi! link goExtraType            Type
hi goBuiltinsType               guifg=#FF876D guibg=NONE gui=NONE
hi! link goSignedInts           goBuiltinsType
hi! link goUnsignedInts         goBuiltinsType
hi! link goFloats               goBuiltinsType
hi! link goComplexes            goBuiltinsType
hi goConstBuiltin               guifg=#FEF998 guibg=NONE gui=NONE
hi! link goPredefinedIdentifiers goConstBuiltin
hi goBuiltins                   guifg=#FEF998 guibg=NONE gui=NONE
hi! link goFunction             Function
hi! link goFunctionCall         Function
hi! link goOperator             Operator
hi! link goPointerOperator      Operator
hi! link goVarArgs              Operator
hi goProperty                   guifg=#AEE6FC guibg=NONE gui=NONE
hi! link goField                goProperty
hi goBrackets                   guifg=#55A2FF guibg=NONE gui=NONE
hi! link goParen                goBrackets
hi! link goBlock                goBrackets

" SQL
hi! link sqlKeyword              Keyword
hi! link sqlStatement            Keyword
hi! link sqlOperator             Keyword
hi! link sqlType                 goBuiltinsType
hi! link sqlSpecial              goConstBuiltin
hi! link sqlString               String
hi! link sqlNumber               Number
hi! link sqlComment              Comment

" Markdown
hi markdownH1                   guifg=#72E7CC guibg=#152632 gui=bold
hi markdownH2                   guifg=#72E7CC guibg=#152632 gui=bold
hi markdownH3                   guifg=#72E7CC guibg=#152632 gui=bold
hi markdownH4                   guifg=#72E7CC guibg=#152632 gui=bold
hi markdownH5                   guifg=#72E7CC guibg=#152632 gui=bold
hi markdownH6                   guifg=#72E7CC guibg=#152632 gui=bold
hi! link markdownHeadingRule     markdownH1
hi! link markdownHeadingDelimiter markdownH1
hi markdownBold                 guifg=#FF876D guibg=NONE    gui=bold
hi markdownItalic               guifg=#FF5266 guibg=NONE    gui=italic
hi markdownStrike               guifg=#606870 guibg=NONE    gui=strikethrough
hi markdownCode                 guifg=#FEF998 guibg=#152D37 gui=NONE
hi markdownCodeBlock            guifg=#FCEEA8 guibg=NONE    gui=NONE
hi markdownCodeDelimiter        guifg=#FEF998 guibg=#152D37 gui=NONE
hi markdownLinkText             guifg=#FF6090 guibg=NONE    gui=NONE
hi markdownUrl                  guifg=#20C8B0 guibg=NONE    gui=NONE
hi markdownListMarker           guifg=#72E7CC guibg=NONE    gui=NONE
hi markdownBlockquote           guifg=#606870 guibg=NONE    gui=italic

" JSON / YAML / TOML
hi jsonKeyword                  guifg=#72E7CC guibg=NONE gui=NONE
hi! link jsonString              String
hi! link jsonNumber              Number
hi! link jsonBoolean             Boolean
hi! link jsonNull                goConstBuiltin
hi yamlBlockMappingKey          guifg=#72E7CC guibg=NONE gui=NONE
hi tomlKey                      guifg=#72E7CC guibg=NONE gui=NONE
hi tomlTable                    guifg=#FFD088 guibg=NONE gui=NONE

" Python / Rust / JS / TS / HTML / CSS
hi! link pythonBuiltin           goBuiltins
hi! link pythonDecorator         Special
hi! link pythonDecoratorName     Special
hi! link rustType                goBuiltinsType
hi! link rustLifetime            Function
hi! link rustAttribute           Special
hi! link htmlTagName             Tag
hi! link htmlArg                 goProperty
hi! link cssClassName            Type
hi! link cssIdentifier           Function
hi! link cssProp                 goProperty
