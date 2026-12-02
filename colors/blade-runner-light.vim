" Blade Runner Light colorscheme for Neovim and MacVim / Vim 9
" Generated from lua/blade-runner/light/palette.lua by scripts/build.lua — do not edit by hand.

if has('nvim')
  lua require("blade-runner").load("light")
  finish
endif

hi clear
if exists('syntax_on')
  syntax reset
endif

set background=light
let g:colors_name = 'blade-runner-light'

let g:terminal_ansi_colors = ['#1A2233', '#C8103F', '#0E7A64', '#946000', '#1F5FB8', '#C2125C', '#0A7682', '#D8D4CC', '#5E6A7D', '#D62A58', '#13876F', '#A56E0A', '#2F6CC0', '#C93578', '#0E8593', '#FFFFFF']

" Editor UI
hi Added guifg=#0A735F guibg=#C3D6D1 gui=NONE ctermfg=23 ctermbg=252 cterm=NONE
hi Changed guifg=#8A5E14 guibg=#E3D6C2 gui=NONE ctermfg=94 ctermbg=187 cterm=NONE
hi ColorColumn guibg=#EAE7E1 gui=NONE ctermbg=254 cterm=NONE
hi Conceal guifg=#5A6575 gui=NONE ctermfg=60 cterm=NONE
hi CurSearch guifg=#F3F1EC guibg=#9A5A00 gui=NONE ctermfg=255 ctermbg=94 cterm=NONE
hi Cursor guifg=#F3F1EC guibg=#CC1256 gui=NONE ctermfg=255 ctermbg=161 cterm=NONE
hi CursorColumn guibg=#EAE7E1 gui=NONE ctermbg=254 cterm=NONE
hi CursorIM guifg=#F3F1EC guibg=#CC1256 gui=NONE ctermfg=255 ctermbg=161 cterm=NONE
hi CursorLine guibg=#EAE7E1 gui=NONE ctermbg=254 cterm=NONE
hi CursorLineFold guifg=#9A5A00 guibg=#EAE7E1 gui=NONE ctermfg=94 ctermbg=254 cterm=NONE
hi CursorLineNr guifg=#9A5A00 guibg=#EAE7E1 gui=NONE ctermfg=94 ctermbg=254 cterm=NONE
hi CursorLineSign guibg=#EAE7E1 gui=NONE ctermbg=254 cterm=NONE
hi DiffAdd guibg=#C3D6D1 gui=NONE ctermbg=252 cterm=NONE
hi DiffChange guibg=#E3D6C2 gui=NONE ctermbg=187 cterm=NONE
hi DiffDelete guifg=#C40A3C guibg=#EBCCD0 gui=NONE ctermfg=161 ctermbg=188 cterm=NONE
hi DiffText guibg=#A6C7C2 gui=NONE ctermbg=250 cterm=NONE
hi Directory guifg=#0A735F gui=NONE ctermfg=23 cterm=NONE
hi EndOfBuffer guifg=#F3F1EC guibg=#F3F1EC gui=NONE ctermfg=255 ctermbg=255 cterm=NONE
hi ErrorMsg guifg=#C8002C gui=bold ctermfg=160 cterm=bold
hi FloatBorder guifg=#C9C5BD guibg=#E9E6DF gui=NONE ctermfg=251 ctermbg=254 cterm=NONE
hi FloatTitle guifg=#0A735F guibg=#E9E6DF gui=bold ctermfg=23 ctermbg=254 cterm=bold
hi FoldColumn guifg=#A8ADB4 guibg=#F3F1EC gui=NONE ctermfg=145 ctermbg=255 cterm=NONE
hi Folded guifg=#6E7782 guibg=#EAE7E1 gui=italic ctermfg=243 ctermbg=254 cterm=italic
hi IncSearch guifg=#F3F1EC guibg=#CC1256 gui=NONE ctermfg=255 ctermbg=161 cterm=NONE
hi LineNr guifg=#A8ADB4 guibg=#F3F1EC gui=NONE ctermfg=145 ctermbg=255 cterm=NONE
hi LineNrAbove guifg=#A8ADB4 guibg=#F3F1EC gui=NONE ctermfg=145 ctermbg=255 cterm=NONE
hi LineNrBelow guifg=#A8ADB4 guibg=#F3F1EC gui=NONE ctermfg=145 ctermbg=255 cterm=NONE
hi MatchParen guifg=#756C00 guibg=#C4D1E1 gui=NONE ctermfg=94 ctermbg=252 cterm=NONE
hi ModeMsg guifg=#0A735F gui=NONE ctermfg=23 cterm=NONE
hi MoreMsg guifg=#0A735F gui=NONE ctermfg=23 cterm=NONE
hi MsgArea guifg=#1A2233 guibg=#F3F1EC gui=NONE ctermfg=235 ctermbg=255 cterm=NONE
hi NonText guifg=#DDD9D1 gui=NONE ctermfg=188 cterm=NONE
hi Normal guifg=#1A2233 guibg=#F3F1EC gui=NONE ctermfg=235 ctermbg=255 cterm=NONE
hi NormalFloat guifg=#1A2233 guibg=#E9E6DF gui=NONE ctermfg=235 ctermbg=254 cterm=NONE
hi NormalNC guifg=#1A2233 guibg=#F3F1EC gui=NONE ctermfg=235 ctermbg=255 cterm=NONE
hi Pmenu guifg=#1A2233 guibg=#E9E6DF gui=NONE ctermfg=235 ctermbg=254 cterm=NONE
hi PmenuExtra guifg=#5A6575 guibg=#E9E6DF gui=NONE ctermfg=60 ctermbg=254 cterm=NONE
hi PmenuExtraSel guifg=#1A2233 guibg=#C9DCF5 gui=NONE ctermfg=235 ctermbg=189 cterm=NONE
hi PmenuKind guifg=#8A5E14 guibg=#E9E6DF gui=NONE ctermfg=94 ctermbg=254 cterm=NONE
hi PmenuKindSel guifg=#8A5E14 guibg=#C9DCF5 gui=NONE ctermfg=94 ctermbg=189 cterm=NONE
hi PmenuSbar guibg=#E9E6DF gui=NONE ctermbg=254 cterm=NONE
hi PmenuSel guifg=#FFFFFF guibg=#C9DCF5 gui=NONE ctermfg=231 ctermbg=189 cterm=NONE
hi PmenuThumb guibg=#C9C5BD gui=NONE ctermbg=251 cterm=NONE
hi Question guifg=#0A735F gui=NONE ctermfg=23 cterm=NONE
hi QuickFixLine guibg=#EAE7E1 gui=NONE ctermbg=254 cterm=NONE
hi Removed guifg=#C8103F guibg=#EBCCD0 gui=NONE ctermfg=161 ctermbg=188 cterm=NONE
hi Search guifg=#1A2233 guibg=#D9C3A5 gui=NONE ctermfg=235 ctermbg=181 cterm=NONE
hi SignColumn guifg=#A8ADB4 guibg=#F3F1EC gui=NONE ctermfg=145 ctermbg=255 cterm=NONE
hi SpecialKey guifg=#A8ADB4 gui=NONE ctermfg=145 cterm=NONE
hi SpellBad guisp=#C8002C gui=undercurl ctermfg=160 cterm=underline
hi SpellCap guisp=#B23C08 gui=undercurl ctermfg=130 cterm=underline
hi SpellLocal guisp=#3D6A96 gui=undercurl ctermfg=60 cterm=underline
hi SpellRare guisp=#5A6575 gui=undercurl ctermfg=60 cterm=underline
hi StatusLine guifg=#1A2233 guibg=#E9E6DF gui=NONE ctermfg=235 ctermbg=254 cterm=NONE
hi StatusLineNC guifg=#6E7782 guibg=#E9E6DF gui=NONE ctermfg=243 ctermbg=254 cterm=NONE
hi StatusLineTerm guifg=#1A2233 guibg=#E9E6DF gui=NONE ctermfg=235 ctermbg=254 cterm=NONE
hi StatusLineTermNC guifg=#6E7782 guibg=#E9E6DF gui=NONE ctermfg=243 ctermbg=254 cterm=NONE
hi Substitute guifg=#F3F1EC guibg=#C4245F gui=NONE ctermfg=255 ctermbg=161 cterm=NONE
hi TabLine guifg=#5A6575 guibg=#E9E6DF gui=NONE ctermfg=60 ctermbg=254 cterm=NONE
hi TabLineFill guifg=#5A6575 guibg=#E9E6DF gui=NONE ctermfg=60 ctermbg=254 cterm=NONE
hi TabLineSel guifg=#1A2233 guibg=#F3F1EC gui=NONE ctermfg=235 ctermbg=255 cterm=NONE
hi TermCursor guifg=#F3F1EC guibg=#CC1256 gui=NONE ctermfg=255 ctermbg=161 cterm=NONE
hi TermCursorNC guifg=#F3F1EC guibg=#5A6575 gui=NONE ctermfg=255 ctermbg=60 cterm=NONE
hi Title guifg=#0A735F gui=bold ctermfg=23 cterm=bold
hi VertSplit guifg=#DAD6CE guibg=#F3F1EC gui=NONE ctermfg=188 ctermbg=255 cterm=NONE
hi Visual guibg=#BDCCDF gui=NONE ctermbg=152 cterm=NONE
hi VisualNOS guibg=#BDCCDF gui=NONE ctermbg=152 cterm=NONE
hi WarningMsg guifg=#B23C08 gui=NONE ctermfg=130 cterm=NONE
hi Whitespace guifg=#DDD9D1 gui=NONE ctermfg=188 cterm=NONE
hi WildMenu guifg=#FFFFFF guibg=#C9DCF5 gui=NONE ctermfg=231 ctermbg=189 cterm=NONE
hi WinBar guifg=#5A6575 guibg=#E9E6DF gui=NONE ctermfg=60 ctermbg=254 cterm=NONE
hi WinBarNC guifg=#6E7782 guibg=#E9E6DF gui=NONE ctermfg=243 ctermbg=254 cterm=NONE
hi WinSeparator guifg=#DAD6CE guibg=#F3F1EC gui=NONE ctermfg=188 ctermbg=255 cterm=NONE
hi diffAdded guifg=#0A735F guibg=#C3D6D1 gui=NONE ctermfg=23 ctermbg=252 cterm=NONE
hi diffChanged guifg=#8A5E14 guibg=#E3D6C2 gui=NONE ctermfg=94 ctermbg=187 cterm=NONE
hi diffFile guifg=#1F5FB8 gui=NONE ctermfg=25 cterm=NONE
hi diffIndexLine guifg=#5A6575 gui=NONE ctermfg=60 cterm=NONE
hi diffLine guifg=#5A6575 gui=NONE ctermfg=60 cterm=NONE
hi diffNewFile guifg=#0A735F gui=NONE ctermfg=23 cterm=NONE
hi diffOldFile guifg=#C8103F gui=NONE ctermfg=161 cterm=NONE
hi diffRemoved guifg=#C8103F guibg=#EBCCD0 gui=NONE ctermfg=161 ctermbg=188 cterm=NONE
hi diffSubname guifg=#5A6575 gui=NONE ctermfg=60 cterm=NONE
hi lCursor guifg=#F3F1EC guibg=#CC1256 gui=NONE ctermfg=255 ctermbg=161 cterm=NONE

" Standard Syntax
hi BladeRunnerSqlKeyword guifg=#6B5A2E gui=bold ctermfg=239 cterm=bold
hi Boolean guifg=#756C00 gui=NONE ctermfg=94 cterm=NONE
hi Character guifg=#756C00 gui=NONE ctermfg=94 cterm=NONE
hi Comment guifg=#6E7782 gui=italic ctermfg=243 cterm=italic
hi Conditional guifg=#C4245F gui=NONE ctermfg=161 cterm=NONE
hi Constant guifg=#1A2233 gui=NONE ctermfg=235 cterm=NONE
hi Debug guifg=#C8103F gui=NONE ctermfg=161 cterm=NONE
hi Define guifg=#C4245F gui=NONE ctermfg=161 cterm=NONE
hi Delimiter guifg=#5A6575 gui=NONE ctermfg=60 cterm=NONE
hi Error guifg=#C8002C gui=NONE ctermfg=160 cterm=NONE
hi Exception guifg=#C4245F gui=NONE ctermfg=161 cterm=NONE
hi Float guifg=#C8103F gui=NONE ctermfg=161 cterm=NONE
hi Function guifg=#0A735F gui=NONE ctermfg=23 cterm=NONE
hi Identifier guifg=#1A2233 gui=NONE ctermfg=235 cterm=NONE
hi Include guifg=#C4245F gui=NONE ctermfg=161 cterm=NONE
hi Keyword guifg=#C4245F gui=NONE ctermfg=161 cterm=NONE
hi Label guifg=#8A5E14 gui=NONE ctermfg=94 cterm=NONE
hi Macro guifg=#C4245F gui=NONE ctermfg=161 cterm=NONE
hi Number guifg=#C8103F gui=NONE ctermfg=161 cterm=NONE
hi Operator guifg=#1F5FB8 gui=NONE ctermfg=25 cterm=NONE
hi PreCondit guifg=#C4245F gui=NONE ctermfg=161 cterm=NONE
hi PreProc guifg=#C4245F gui=NONE ctermfg=161 cterm=NONE
hi Repeat guifg=#C4245F gui=NONE ctermfg=161 cterm=NONE
hi Special guifg=#756C00 gui=NONE ctermfg=94 cterm=NONE
hi SpecialChar guifg=#756C00 gui=NONE ctermfg=94 cterm=NONE
hi SpecialComment guifg=#6E7782 gui=italic ctermfg=243 cterm=italic
hi Statement guifg=#C4245F gui=NONE ctermfg=161 cterm=NONE
hi StorageClass guifg=#C4245F gui=NONE ctermfg=161 cterm=NONE
hi String guifg=#6B5A2E gui=NONE ctermfg=239 cterm=NONE
hi Structure guifg=#C4245F gui=NONE ctermfg=161 cterm=NONE
hi Tag guifg=#0A735F gui=NONE ctermfg=23 cterm=NONE
hi Todo guifg=#756C00 gui=bold ctermfg=94 cterm=bold
hi Type guifg=#8A5E14 gui=NONE ctermfg=94 cterm=NONE
hi Typedef guifg=#C4245F gui=NONE ctermfg=161 cterm=NONE
hi Underlined guifg=#067266 gui=underline ctermfg=23 cterm=underline

" Filetypes
hi cssClassName guifg=#8A5E14 gui=NONE ctermfg=94 cterm=NONE
hi cssIdentifier guifg=#0A735F gui=NONE ctermfg=23 cterm=NONE
hi cssProp guifg=#24698A gui=NONE ctermfg=24 cterm=NONE
hi cssPseudoClassId guifg=#756C00 gui=italic ctermfg=94 cterm=italic
hi goBuiltins guifg=#756C00 gui=NONE ctermfg=94 cterm=NONE
hi goComplexes guifg=#B23F1C gui=NONE ctermfg=130 cterm=NONE
hi goConditional guifg=#C4245F gui=NONE ctermfg=161 cterm=NONE
hi goDeclType guifg=#C4245F gui=NONE ctermfg=161 cterm=NONE
hi goDeclaration guifg=#C4245F gui=NONE ctermfg=161 cterm=NONE
hi goDirective guifg=#C4245F gui=NONE ctermfg=161 cterm=NONE
hi goExtraType guifg=#8A5E14 gui=NONE ctermfg=94 cterm=NONE
hi goField guifg=#24698A gui=NONE ctermfg=24 cterm=NONE
hi goFloats guifg=#B23F1C gui=NONE ctermfg=130 cterm=NONE
hi goFunction guifg=#0A735F gui=NONE ctermfg=23 cterm=NONE
hi goFunctionCall guifg=#0A735F gui=NONE ctermfg=23 cterm=NONE
hi goImport guifg=#C4245F gui=NONE ctermfg=161 cterm=NONE
hi goOperator guifg=#1F5FB8 gui=NONE ctermfg=25 cterm=NONE
hi goPackage guifg=#C4245F gui=NONE ctermfg=161 cterm=NONE
hi goPointerOperator guifg=#1F5FB8 gui=NONE ctermfg=25 cterm=NONE
hi goPredefinedIdentifiers guifg=#756C00 gui=NONE ctermfg=94 cterm=NONE
hi goReceiverType guifg=#8A5E14 gui=NONE ctermfg=94 cterm=NONE
hi goRepeat guifg=#C4245F gui=NONE ctermfg=161 cterm=NONE
hi goSignedInts guifg=#B23F1C gui=NONE ctermfg=130 cterm=NONE
hi goStatement guifg=#C4245F gui=NONE ctermfg=161 cterm=NONE
hi goType guifg=#B23F1C gui=NONE ctermfg=130 cterm=NONE
hi goTypeConstructor guifg=#8A5E14 gui=NONE ctermfg=94 cterm=NONE
hi goTypeDecl guifg=#C4245F gui=NONE ctermfg=161 cterm=NONE
hi goTypeName guifg=#8A5E14 gui=NONE ctermfg=94 cterm=NONE
hi goUnsignedInts guifg=#B23F1C gui=NONE ctermfg=130 cterm=NONE
hi goVarArgs guifg=#1F5FB8 gui=NONE ctermfg=25 cterm=NONE
hi htmlArg guifg=#24698A gui=NONE ctermfg=24 cterm=NONE
hi htmlSpecialTagName guifg=#0A735F gui=NONE ctermfg=23 cterm=NONE
hi htmlTagName guifg=#0A735F gui=NONE ctermfg=23 cterm=NONE
hi jsonBoolean guifg=#756C00 gui=NONE ctermfg=94 cterm=NONE
hi jsonKeyword guifg=#0A735F gui=NONE ctermfg=23 cterm=NONE
hi jsonNull guifg=#756C00 gui=NONE ctermfg=94 cterm=NONE
hi jsonNumber guifg=#C8103F gui=NONE ctermfg=161 cterm=NONE
hi jsonString guifg=#6B5A2E gui=NONE ctermfg=239 cterm=NONE
hi luaFunction guifg=#C4245F gui=NONE ctermfg=161 cterm=NONE
hi markdownBlockquote guifg=#6E7782 gui=italic ctermfg=243 cterm=italic
hi markdownBold guifg=#B23F1C gui=bold ctermfg=130 cterm=bold
hi markdownCode guifg=#756C00 guibg=#DCE4DF gui=NONE ctermfg=94 ctermbg=254 cterm=NONE
hi markdownCodeBlock guifg=#6B5A2E gui=NONE ctermfg=239 cterm=NONE
hi markdownCodeDelimiter guifg=#756C00 guibg=#DCE4DF gui=NONE ctermfg=94 ctermbg=254 cterm=NONE
hi markdownH1 guifg=#0A735F guibg=#E3E8E3 gui=bold ctermfg=23 ctermbg=254 cterm=bold
hi markdownH2 guifg=#0A735F guibg=#E3E8E3 gui=bold ctermfg=23 ctermbg=254 cterm=bold
hi markdownH3 guifg=#0A735F guibg=#E3E8E3 gui=bold ctermfg=23 ctermbg=254 cterm=bold
hi markdownH4 guifg=#0A735F guibg=#E3E8E3 gui=bold ctermfg=23 ctermbg=254 cterm=bold
hi markdownH5 guifg=#0A735F guibg=#E3E8E3 gui=bold ctermfg=23 ctermbg=254 cterm=bold
hi markdownH6 guifg=#0A735F guibg=#E3E8E3 gui=bold ctermfg=23 ctermbg=254 cterm=bold
hi markdownItalic guifg=#C8103F gui=italic ctermfg=161 cterm=italic
hi markdownLinkText guifg=#C2185C gui=NONE ctermfg=125 cterm=NONE
hi markdownListMarker guifg=#0A735F gui=NONE ctermfg=23 cterm=NONE
hi markdownStrike guifg=#6E7782 gui=strikethrough ctermfg=243 cterm=NONE
hi markdownUrl guifg=#067266 gui=NONE ctermfg=23 cterm=NONE
hi pythonBoolean guifg=#756C00 gui=NONE ctermfg=94 cterm=NONE
hi pythonBuiltin guifg=#756C00 gui=NONE ctermfg=94 cterm=NONE
hi pythonConstant guifg=#756C00 gui=NONE ctermfg=94 cterm=NONE
hi pythonDecorator guifg=#756C00 gui=italic ctermfg=94 cterm=italic
hi pythonDecoratorName guifg=#756C00 gui=italic ctermfg=94 cterm=italic
hi pythonNone guifg=#756C00 gui=NONE ctermfg=94 cterm=NONE
hi rustAttribute guifg=#756C00 gui=italic ctermfg=94 cterm=italic
hi rustDerive guifg=#756C00 gui=italic ctermfg=94 cterm=italic
hi rustDeriveTrait guifg=#8A5E14 gui=NONE ctermfg=94 cterm=NONE
hi rustLifetime guifg=#0A735F gui=NONE ctermfg=23 cterm=NONE
hi rustMacro guifg=#0A735F gui=NONE ctermfg=23 cterm=NONE
hi rustModPath guifg=#8A5E14 gui=NONE ctermfg=94 cterm=NONE
hi rustTrait guifg=#8A5E14 gui=NONE ctermfg=94 cterm=NONE
hi rustType guifg=#B23F1C gui=NONE ctermfg=130 cterm=NONE
hi sqlComment guifg=#6E7782 gui=italic ctermfg=243 cterm=italic
hi sqlKeyword guifg=#C4245F gui=NONE ctermfg=161 cterm=NONE
hi sqlNumber guifg=#C8103F gui=NONE ctermfg=161 cterm=NONE
hi sqlOperator guifg=#C4245F gui=NONE ctermfg=161 cterm=NONE
hi sqlSpecial guifg=#756C00 gui=NONE ctermfg=94 cterm=NONE
hi sqlStatement guifg=#C4245F gui=NONE ctermfg=161 cterm=NONE
hi sqlString guifg=#6B5A2E gui=NONE ctermfg=239 cterm=NONE
hi sqlType guifg=#B23F1C gui=NONE ctermfg=130 cterm=NONE
hi tomlKey guifg=#0A735F gui=NONE ctermfg=23 cterm=NONE
hi tomlTable guifg=#8A5E14 gui=NONE ctermfg=94 cterm=NONE
hi typescriptAliasDeclaration guifg=#8A5E14 gui=NONE ctermfg=94 cterm=NONE
hi typescriptBraces guifg=#1F5FB8 gui=NONE ctermfg=25 cterm=NONE
hi typescriptCall guifg=#0A735F gui=NONE ctermfg=23 cterm=NONE
hi typescriptClassName guifg=#8A5E14 gui=NONE ctermfg=94 cterm=NONE
hi typescriptFuncName guifg=#0A735F gui=NONE ctermfg=23 cterm=NONE
hi typescriptGlobal guifg=#1A2233 gui=NONE ctermfg=235 cterm=NONE
hi typescriptGlobalMethod guifg=#0A735F gui=NONE ctermfg=23 cterm=NONE
hi typescriptInterfaceName guifg=#8A5E14 gui=NONE ctermfg=94 cterm=NONE
hi typescriptMember guifg=#24698A gui=NONE ctermfg=24 cterm=NONE
hi typescriptParens guifg=#1F5FB8 gui=NONE ctermfg=25 cterm=NONE
hi typescriptPredefinedType guifg=#B23F1C gui=NONE ctermfg=130 cterm=NONE
hi typescriptProp guifg=#24698A gui=NONE ctermfg=24 cterm=NONE
hi typescriptRegexpString guifg=#756C00 guibg=#E9E6D9 gui=NONE ctermfg=94 ctermbg=254 cterm=NONE
hi typescriptTypeReference guifg=#8A5E14 gui=NONE ctermfg=94 cterm=NONE
hi yamlBlockMappingKey guifg=#0A735F gui=NONE ctermfg=23 cterm=NONE
hi yamlBool guifg=#756C00 gui=NONE ctermfg=94 cterm=NONE
hi yamlNull guifg=#756C00 gui=NONE ctermfg=94 cterm=NONE
hi! link markdownHeadingDelimiter markdownH1
hi! link markdownHeadingRule markdownH1
