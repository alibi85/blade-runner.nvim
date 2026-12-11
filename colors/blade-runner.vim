" Blade Runner colorscheme for Neovim and MacVim / Vim 9
" Generated from lua/blade-runner/palette.lua by scripts/build.lua — do not edit by hand.

if has('nvim')
  lua require("blade-runner").load()
  finish
endif

hi clear
if exists('syntax_on')
  syntax reset
endif

set background=dark
let g:colors_name = 'blade-runner'

let g:terminal_ansi_colors = ['#3B4658', '#F2245C', '#34BA9A', '#FFD088', '#3878D0', '#FF2870', '#1DB6BD', '#E8EEF5', '#606870', '#FF876D', '#72E7CC', '#FEF998', '#62C8FF', '#FF83A8', '#84F9FC', '#FFFFFF']

" Editor UI
hi Added guifg=#72E7CC guibg=#16313A gui=NONE ctermfg=80 ctermbg=235 cterm=NONE
hi Changed guifg=#FFD088 guibg=#302D2B gui=NONE ctermfg=222 ctermbg=236 cterm=NONE
hi ColorColumn guibg=#1B2335 gui=NONE ctermbg=235 cterm=NONE
hi Conceal guifg=#8090A0 gui=NONE ctermfg=103 cterm=NONE
hi CurSearch guifg=#E8EEF5 guibg=#911D5F gui=bold ctermfg=255 ctermbg=89 cterm=bold
hi Cursor guifg=#141A28 guibg=#FF2870 gui=NONE ctermfg=234 ctermbg=197 cterm=NONE
hi CursorColumn guibg=#1B2335 gui=NONE ctermbg=235 cterm=NONE
hi CursorIM guifg=#141A28 guibg=#FF2870 gui=NONE ctermfg=234 ctermbg=197 cterm=NONE
hi CursorLine guibg=#1B2335 gui=NONE ctermbg=235 cterm=NONE
hi CursorLineFold guifg=#F0B040 guibg=#1B2335 gui=NONE ctermfg=215 ctermbg=235 cterm=NONE
hi CursorLineNr guifg=#F0B040 guibg=#1B2335 gui=NONE ctermfg=215 ctermbg=235 cterm=NONE
hi CursorLineSign guibg=#1B2335 gui=NONE ctermbg=235 cterm=NONE
hi DiffAdd guibg=#16313A gui=NONE ctermbg=235 cterm=NONE
hi DiffChange guibg=#302D2B gui=NONE ctermbg=236 cterm=NONE
hi DiffDelete guifg=#EE0850 guibg=#34172E gui=NONE ctermfg=197 ctermbg=235 cterm=NONE
hi DiffText guibg=#174046 gui=NONE ctermbg=236 cterm=NONE
hi Directory guifg=#72E7CC gui=NONE ctermfg=80 cterm=NONE
hi EndOfBuffer guifg=#141A28 guibg=#141A28 gui=NONE ctermfg=234 ctermbg=234 cterm=NONE
hi ErrorMsg guifg=#FF0040 gui=bold ctermfg=197 cterm=bold
hi FloatBorder guifg=#303840 guibg=#101520 gui=NONE ctermfg=237 ctermbg=233 cterm=NONE
hi FloatTitle guifg=#72E7CC guibg=#101520 gui=bold ctermfg=80 ctermbg=233 cterm=bold
hi FoldColumn guifg=#404850 guibg=#141A28 gui=NONE ctermfg=238 ctermbg=234 cterm=NONE
hi Folded guifg=#606870 guibg=#1B2335 gui=italic ctermfg=242 ctermbg=235 cterm=italic
hi IncSearch guifg=#141A28 guibg=#FF2870 gui=NONE ctermfg=234 ctermbg=197 cterm=NONE
hi LineNr guifg=#404850 guibg=#141A28 gui=NONE ctermfg=238 ctermbg=234 cterm=NONE
hi LineNrAbove guifg=#404850 guibg=#141A28 gui=NONE ctermfg=238 ctermbg=234 cterm=NONE
hi LineNrBelow guifg=#404850 guibg=#141A28 gui=NONE ctermfg=238 ctermbg=234 cterm=NONE
hi MatchParen guifg=#FEF998 guibg=#213553 gui=NONE ctermfg=228 ctermbg=237 cterm=NONE
hi ModeMsg guifg=#72E7CC gui=NONE ctermfg=80 cterm=NONE
hi MoreMsg guifg=#72E7CC gui=NONE ctermfg=80 cterm=NONE
hi MsgArea guifg=#E8EEF5 guibg=#141A28 gui=NONE ctermfg=255 ctermbg=234 cterm=NONE
hi NonText guifg=#283242 gui=NONE ctermfg=236 cterm=NONE
hi Normal guifg=#E8EEF5 guibg=#141A28 gui=NONE ctermfg=255 ctermbg=234 cterm=NONE
hi NormalFloat guifg=#E8EEF5 guibg=#101520 gui=NONE ctermfg=255 ctermbg=233 cterm=NONE
hi NormalNC guifg=#E8EEF5 guibg=#141A28 gui=NONE ctermfg=255 ctermbg=234 cterm=NONE
hi Pmenu guifg=#E8EEF5 guibg=#101520 gui=NONE ctermfg=255 ctermbg=233 cterm=NONE
hi PmenuExtra guifg=#8090A0 guibg=#101520 gui=NONE ctermfg=103 ctermbg=233 cterm=NONE
hi PmenuExtraSel guifg=#E8EEF5 guibg=#1858A8 gui=NONE ctermfg=255 ctermbg=25 cterm=NONE
hi PmenuKind guifg=#FFD088 guibg=#101520 gui=NONE ctermfg=222 ctermbg=233 cterm=NONE
hi PmenuKindSel guifg=#FFD088 guibg=#1858A8 gui=NONE ctermfg=222 ctermbg=25 cterm=NONE
hi PmenuSbar guibg=#101520 gui=NONE ctermbg=233 cterm=NONE
hi PmenuSel guifg=#FFFFFF guibg=#1858A8 gui=NONE ctermfg=231 ctermbg=25 cterm=NONE
hi PmenuThumb guibg=#303840 gui=NONE ctermbg=237 cterm=NONE
hi Question guifg=#72E7CC gui=NONE ctermfg=80 cterm=NONE
hi QuickFixLine guibg=#1B2335 gui=NONE ctermbg=235 cterm=NONE
hi Removed guifg=#FF5266 guibg=#34172E gui=NONE ctermfg=203 ctermbg=235 cterm=NONE
hi Search guifg=#E8EEF5 guibg=#332969 gui=NONE ctermfg=255 ctermbg=238 cterm=NONE
hi SignColumn guifg=#404850 guibg=#141A28 gui=NONE ctermfg=238 ctermbg=234 cterm=NONE
hi SpecialKey guifg=#404850 gui=NONE ctermfg=238 cterm=NONE
hi SpellBad guisp=#FF0040 gui=undercurl ctermfg=197 cterm=underline
hi SpellCap guisp=#EB4614 gui=undercurl ctermfg=166 cterm=underline
hi SpellLocal guisp=#80A8D0 gui=undercurl ctermfg=110 cterm=underline
hi SpellRare guisp=#8090A0 gui=undercurl ctermfg=103 cterm=underline
hi StatusLine guifg=#E8EEF5 guibg=#101520 gui=NONE ctermfg=255 ctermbg=233 cterm=NONE
hi StatusLineNC guifg=#606870 guibg=#101520 gui=NONE ctermfg=242 ctermbg=233 cterm=NONE
hi StatusLineTerm guifg=#E8EEF5 guibg=#101520 gui=NONE ctermfg=255 ctermbg=233 cterm=NONE
hi StatusLineTermNC guifg=#606870 guibg=#101520 gui=NONE ctermfg=242 ctermbg=233 cterm=NONE
hi Substitute guifg=#141A28 guibg=#FF83A8 gui=NONE ctermfg=234 ctermbg=211 cterm=NONE
hi TabLine guifg=#8090A0 guibg=#101520 gui=NONE ctermfg=103 ctermbg=233 cterm=NONE
hi TabLineFill guifg=#8090A0 guibg=#101520 gui=NONE ctermfg=103 ctermbg=233 cterm=NONE
hi TabLineSel guifg=#E8EEF5 guibg=#141A28 gui=NONE ctermfg=255 ctermbg=234 cterm=NONE
hi TermCursor guifg=#141A28 guibg=#FF2870 gui=NONE ctermfg=234 ctermbg=197 cterm=NONE
hi TermCursorNC guifg=#141A28 guibg=#8090A0 gui=NONE ctermfg=234 ctermbg=103 cterm=NONE
hi Title guifg=#72E7CC gui=bold ctermfg=80 cterm=bold
hi VertSplit guifg=#242C38 guibg=#141A28 gui=NONE ctermfg=236 ctermbg=234 cterm=NONE
hi Visual guibg=#16335B gui=NONE ctermbg=237 cterm=NONE
hi VisualNOS guibg=#16335B gui=NONE ctermbg=237 cterm=NONE
hi WarningMsg guifg=#EB4614 gui=NONE ctermfg=166 cterm=NONE
hi Whitespace guifg=#283242 gui=NONE ctermfg=236 cterm=NONE
hi WildMenu guifg=#FFFFFF guibg=#1858A8 gui=NONE ctermfg=231 ctermbg=25 cterm=NONE
hi WinBar guifg=#8090A0 guibg=#101520 gui=NONE ctermfg=103 ctermbg=233 cterm=NONE
hi WinBarNC guifg=#606870 guibg=#101520 gui=NONE ctermfg=242 ctermbg=233 cterm=NONE
hi WinSeparator guifg=#242C38 guibg=#141A28 gui=NONE ctermfg=236 ctermbg=234 cterm=NONE
hi diffAdded guifg=#72E7CC guibg=#16313A gui=NONE ctermfg=80 ctermbg=235 cterm=NONE
hi diffChanged guifg=#FFD088 guibg=#302D2B gui=NONE ctermfg=222 ctermbg=236 cterm=NONE
hi diffFile guifg=#55A2FF gui=NONE ctermfg=75 cterm=NONE
hi diffIndexLine guifg=#8090A0 gui=NONE ctermfg=103 cterm=NONE
hi diffLine guifg=#8090A0 gui=NONE ctermfg=103 cterm=NONE
hi diffNewFile guifg=#72E7CC gui=NONE ctermfg=80 cterm=NONE
hi diffOldFile guifg=#FF5266 gui=NONE ctermfg=203 cterm=NONE
hi diffRemoved guifg=#FF5266 guibg=#34172E gui=NONE ctermfg=203 ctermbg=235 cterm=NONE
hi diffSubname guifg=#8090A0 gui=NONE ctermfg=103 cterm=NONE
hi lCursor guifg=#141A28 guibg=#FF2870 gui=NONE ctermfg=234 ctermbg=197 cterm=NONE

" Standard Syntax
hi BladeRunnerLiteral guifg=#FEF998 gui=NONE ctermfg=228 cterm=NONE
hi BladeRunnerModifier guifg=#55A2FF gui=NONE ctermfg=75 cterm=NONE
hi BladeRunnerPrimitive guifg=#FF876D gui=NONE ctermfg=209 cterm=NONE
hi BladeRunnerReceiver guifg=#AEE6FC gui=italic ctermfg=153 cterm=italic
hi BladeRunnerSqlKeyword guifg=#FCEEA8 gui=bold ctermfg=229 cterm=bold
hi Boolean guifg=#FEF998 gui=NONE ctermfg=228 cterm=NONE
hi Character guifg=#FEF998 gui=NONE ctermfg=228 cterm=NONE
hi Comment guifg=#606870 gui=italic ctermfg=242 cterm=italic
hi Conditional guifg=#FF83A8 gui=NONE ctermfg=211 cterm=NONE
hi Constant guifg=#E8EEF5 gui=NONE ctermfg=255 cterm=NONE
hi Debug guifg=#FF5266 gui=NONE ctermfg=203 cterm=NONE
hi Define guifg=#FEF998 gui=NONE ctermfg=228 cterm=NONE
hi Delimiter guifg=#8090A0 gui=NONE ctermfg=103 cterm=NONE
hi Error guifg=#FF0040 gui=NONE ctermfg=197 cterm=NONE
hi Exception guifg=#FF83A8 gui=NONE ctermfg=211 cterm=NONE
hi Float guifg=#FF5266 gui=NONE ctermfg=203 cterm=NONE
hi Function guifg=#72E7CC gui=NONE ctermfg=80 cterm=NONE
hi Identifier guifg=#E8EEF5 gui=NONE ctermfg=255 cterm=NONE
hi Include guifg=#FEF998 gui=NONE ctermfg=228 cterm=NONE
hi Keyword guifg=#FF83A8 gui=NONE ctermfg=211 cterm=NONE
hi Label guifg=#FFD088 gui=NONE ctermfg=222 cterm=NONE
hi Macro guifg=#FEF998 gui=NONE ctermfg=228 cterm=NONE
hi Number guifg=#FF5266 gui=NONE ctermfg=203 cterm=NONE
hi Operator guifg=#55A2FF gui=NONE ctermfg=75 cterm=NONE
hi PreCondit guifg=#FEF998 gui=NONE ctermfg=228 cterm=NONE
hi PreProc guifg=#FEF998 gui=NONE ctermfg=228 cterm=NONE
hi Repeat guifg=#FF83A8 gui=NONE ctermfg=211 cterm=NONE
hi Special guifg=#FEF998 gui=NONE ctermfg=228 cterm=NONE
hi SpecialChar guifg=#FEF998 gui=NONE ctermfg=228 cterm=NONE
hi SpecialComment guifg=#606870 gui=italic ctermfg=242 cterm=italic
hi Statement guifg=#FF83A8 gui=NONE ctermfg=211 cterm=NONE
hi StorageClass guifg=#55A2FF gui=NONE ctermfg=75 cterm=NONE
hi String guifg=#FCEEA8 gui=NONE ctermfg=229 cterm=NONE
hi Structure guifg=#FF83A8 gui=NONE ctermfg=211 cterm=NONE
hi Tag guifg=#72E7CC gui=NONE ctermfg=80 cterm=NONE
hi Todo guifg=#FEF998 gui=bold ctermfg=228 cterm=bold
hi Type guifg=#FFD088 gui=NONE ctermfg=222 cterm=NONE
hi Typedef guifg=#FF83A8 gui=NONE ctermfg=211 cterm=NONE
hi Underlined guifg=#20C8B0 gui=underline ctermfg=43 cterm=underline

" Filetypes
hi cDefine guifg=#FEF998 gui=NONE ctermfg=228 cterm=NONE
hi cInclude guifg=#FEF998 gui=NONE ctermfg=228 cterm=NONE
hi cPreCondit guifg=#FEF998 gui=NONE ctermfg=228 cterm=NONE
hi cPreProc guifg=#FEF998 gui=NONE ctermfg=228 cterm=NONE
hi cStorageClass guifg=#55A2FF gui=NONE ctermfg=75 cterm=NONE
hi cppModifier guifg=#55A2FF gui=NONE ctermfg=75 cterm=NONE
hi cppStorageClass guifg=#55A2FF gui=NONE ctermfg=75 cterm=NONE
hi csAccessModifier guifg=#55A2FF gui=NONE ctermfg=75 cterm=NONE
hi csModifier guifg=#55A2FF gui=NONE ctermfg=75 cterm=NONE
hi csPreCondit guifg=#FEF998 gui=NONE ctermfg=228 cterm=NONE
hi csPreProc guifg=#FEF998 gui=NONE ctermfg=228 cterm=NONE
hi csStorage guifg=#FF83A8 gui=NONE ctermfg=211 cterm=NONE
hi csType guifg=#FF876D gui=NONE ctermfg=209 cterm=NONE
hi cssClassName guifg=#FFD088 gui=NONE ctermfg=222 cterm=NONE
hi cssIdentifier guifg=#72E7CC gui=NONE ctermfg=80 cterm=NONE
hi cssProp guifg=#AEE6FC gui=NONE ctermfg=153 cterm=NONE
hi cssPseudoClassId guifg=#FEF998 gui=italic ctermfg=228 cterm=italic
hi goBuiltins guifg=#FEF998 gui=NONE ctermfg=228 cterm=NONE
hi goComplexes guifg=#FF876D gui=NONE ctermfg=209 cterm=NONE
hi goConditional guifg=#FF83A8 gui=NONE ctermfg=211 cterm=NONE
hi goDeclType guifg=#FF83A8 gui=NONE ctermfg=211 cterm=NONE
hi goDeclaration guifg=#FF83A8 gui=NONE ctermfg=211 cterm=NONE
hi goDirective guifg=#FF83A8 gui=NONE ctermfg=211 cterm=NONE
hi goExtraType guifg=#FFD088 gui=NONE ctermfg=222 cterm=NONE
hi goField guifg=#AEE6FC gui=NONE ctermfg=153 cterm=NONE
hi goFloats guifg=#FF876D gui=NONE ctermfg=209 cterm=NONE
hi goFunction guifg=#72E7CC gui=NONE ctermfg=80 cterm=NONE
hi goFunctionCall guifg=#72E7CC gui=NONE ctermfg=80 cterm=NONE
hi goImport guifg=#FF83A8 gui=NONE ctermfg=211 cterm=NONE
hi goOperator guifg=#55A2FF gui=NONE ctermfg=75 cterm=NONE
hi goPackage guifg=#FF83A8 gui=NONE ctermfg=211 cterm=NONE
hi goPointerOperator guifg=#55A2FF gui=NONE ctermfg=75 cterm=NONE
hi goPredefinedIdentifiers guifg=#FEF998 gui=NONE ctermfg=228 cterm=NONE
hi goReceiverType guifg=#FFD088 gui=NONE ctermfg=222 cterm=NONE
hi goRepeat guifg=#FF83A8 gui=NONE ctermfg=211 cterm=NONE
hi goSignedInts guifg=#FF876D gui=NONE ctermfg=209 cterm=NONE
hi goStatement guifg=#FF83A8 gui=NONE ctermfg=211 cterm=NONE
hi goType guifg=#FF876D gui=NONE ctermfg=209 cterm=NONE
hi goTypeConstructor guifg=#FFD088 gui=NONE ctermfg=222 cterm=NONE
hi goTypeDecl guifg=#FF83A8 gui=NONE ctermfg=211 cterm=NONE
hi goTypeName guifg=#FFD088 gui=NONE ctermfg=222 cterm=NONE
hi goUnsignedInts guifg=#FF876D gui=NONE ctermfg=209 cterm=NONE
hi goVarArgs guifg=#55A2FF gui=NONE ctermfg=75 cterm=NONE
hi htmlArg guifg=#AEE6FC gui=NONE ctermfg=153 cterm=NONE
hi htmlSpecialTagName guifg=#72E7CC gui=NONE ctermfg=80 cterm=NONE
hi htmlTagName guifg=#72E7CC gui=NONE ctermfg=80 cterm=NONE
hi javascriptExport guifg=#55A2FF gui=NONE ctermfg=75 cterm=NONE
hi javascriptIdentifier guifg=#AEE6FC gui=italic ctermfg=153 cterm=italic
hi javascriptVariable guifg=#55A2FF gui=NONE ctermfg=75 cterm=NONE
hi jsonBoolean guifg=#FEF998 gui=NONE ctermfg=228 cterm=NONE
hi jsonKeyword guifg=#72E7CC gui=NONE ctermfg=80 cterm=NONE
hi jsonNull guifg=#FEF998 gui=NONE ctermfg=228 cterm=NONE
hi jsonNumber guifg=#FF5266 gui=NONE ctermfg=203 cterm=NONE
hi jsonString guifg=#FCEEA8 gui=NONE ctermfg=229 cterm=NONE
hi luaFunction guifg=#FF83A8 gui=NONE ctermfg=211 cterm=NONE
hi markdownBlockquote guifg=#606870 gui=italic ctermfg=242 cterm=italic
hi markdownBold guifg=#FF876D gui=bold ctermfg=209 cterm=bold
hi markdownCode guifg=#FEF998 guibg=#152D37 gui=NONE ctermfg=228 ctermbg=235 cterm=NONE
hi markdownCodeBlock guifg=#FCEEA8 gui=NONE ctermfg=229 cterm=NONE
hi markdownCodeDelimiter guifg=#FEF998 guibg=#152D37 gui=NONE ctermfg=228 ctermbg=235 cterm=NONE
hi markdownH1 guifg=#72E7CC guibg=#152632 gui=bold ctermfg=80 ctermbg=235 cterm=bold
hi markdownH2 guifg=#72E7CC guibg=#152632 gui=bold ctermfg=80 ctermbg=235 cterm=bold
hi markdownH3 guifg=#72E7CC guibg=#152632 gui=bold ctermfg=80 ctermbg=235 cterm=bold
hi markdownH4 guifg=#72E7CC guibg=#152632 gui=bold ctermfg=80 ctermbg=235 cterm=bold
hi markdownH5 guifg=#72E7CC guibg=#152632 gui=bold ctermfg=80 ctermbg=235 cterm=bold
hi markdownH6 guifg=#72E7CC guibg=#152632 gui=bold ctermfg=80 ctermbg=235 cterm=bold
hi markdownItalic guifg=#FF5266 gui=italic ctermfg=203 cterm=italic
hi markdownLinkText guifg=#FF6090 gui=NONE ctermfg=204 cterm=NONE
hi markdownListMarker guifg=#72E7CC gui=NONE ctermfg=80 cterm=NONE
hi markdownStrike guifg=#606870 gui=strikethrough ctermfg=242 cterm=NONE
hi markdownUrl guifg=#20C8B0 gui=NONE ctermfg=43 cterm=NONE
hi phpDefine guifg=#FF83A8 gui=NONE ctermfg=211 cterm=NONE
hi phpDocCustomTags guifg=#FEF998 gui=italic ctermfg=228 cterm=italic
hi phpDocTags guifg=#FEF998 gui=italic ctermfg=228 cterm=italic
hi phpSpecialFunction guifg=#72E7CC gui=NONE ctermfg=80 cterm=NONE
hi phpStorageClass guifg=#55A2FF gui=NONE ctermfg=75 cterm=NONE
hi pythonBoolean guifg=#FEF998 gui=NONE ctermfg=228 cterm=NONE
hi pythonBuiltin guifg=#FEF998 gui=NONE ctermfg=228 cterm=NONE
hi pythonClass guifg=#FFD088 gui=NONE ctermfg=222 cterm=NONE
hi pythonClassVar guifg=#AEE6FC gui=italic ctermfg=153 cterm=italic
hi pythonConstant guifg=#FEF998 gui=NONE ctermfg=228 cterm=NONE
hi pythonDecorator guifg=#FEF998 gui=italic ctermfg=228 cterm=italic
hi pythonDecoratorName guifg=#FEF998 gui=italic ctermfg=228 cterm=italic
hi pythonExceptions guifg=#FFD088 gui=NONE ctermfg=222 cterm=NONE
hi pythonInclude guifg=#FF83A8 gui=NONE ctermfg=211 cterm=NONE
hi pythonNone guifg=#FEF998 gui=NONE ctermfg=228 cterm=NONE
hi pythonSelf guifg=#AEE6FC gui=italic ctermfg=153 cterm=italic
hi rubyBoolean guifg=#FEF998 gui=NONE ctermfg=228 cterm=NONE
hi rubyClassVariable guifg=#AEE6FC gui=NONE ctermfg=153 cterm=NONE
hi rubyDefine guifg=#FF83A8 gui=NONE ctermfg=211 cterm=NONE
hi rubyInstanceVariable guifg=#AEE6FC gui=NONE ctermfg=153 cterm=NONE
hi rubyPseudoVariable guifg=#AEE6FC gui=italic ctermfg=153 cterm=italic
hi rustAttribute guifg=#FEF998 gui=italic ctermfg=228 cterm=italic
hi rustDerive guifg=#FEF998 gui=italic ctermfg=228 cterm=italic
hi rustDeriveTrait guifg=#FFD088 gui=NONE ctermfg=222 cterm=NONE
hi rustLifetime guifg=#72E7CC gui=NONE ctermfg=80 cterm=NONE
hi rustMacro guifg=#72E7CC gui=NONE ctermfg=80 cterm=NONE
hi rustModPath guifg=#FFD088 gui=NONE ctermfg=222 cterm=NONE
hi rustSelf guifg=#AEE6FC gui=italic ctermfg=153 cterm=italic
hi rustStorage guifg=#FF83A8 gui=NONE ctermfg=211 cterm=NONE
hi rustTrait guifg=#FFD088 gui=NONE ctermfg=222 cterm=NONE
hi rustType guifg=#FF876D gui=NONE ctermfg=209 cterm=NONE
hi sqlComment guifg=#606870 gui=italic ctermfg=242 cterm=italic
hi sqlKeyword guifg=#FF83A8 gui=NONE ctermfg=211 cterm=NONE
hi sqlNumber guifg=#FF5266 gui=NONE ctermfg=203 cterm=NONE
hi sqlOperator guifg=#FF83A8 gui=NONE ctermfg=211 cterm=NONE
hi sqlSpecial guifg=#FEF998 gui=NONE ctermfg=228 cterm=NONE
hi sqlStatement guifg=#FF83A8 gui=NONE ctermfg=211 cterm=NONE
hi sqlString guifg=#FCEEA8 gui=NONE ctermfg=229 cterm=NONE
hi sqlType guifg=#FF876D gui=NONE ctermfg=209 cterm=NONE
hi tomlKey guifg=#72E7CC gui=NONE ctermfg=80 cterm=NONE
hi tomlTable guifg=#FFD088 gui=NONE ctermfg=222 cterm=NONE
hi typescriptAccessibilityModifier guifg=#55A2FF gui=NONE ctermfg=75 cterm=NONE
hi typescriptAliasDeclaration guifg=#FFD088 gui=NONE ctermfg=222 cterm=NONE
hi typescriptBraces guifg=#55A2FF gui=NONE ctermfg=75 cterm=NONE
hi typescriptCall guifg=#72E7CC gui=NONE ctermfg=80 cterm=NONE
hi typescriptClassName guifg=#FFD088 gui=NONE ctermfg=222 cterm=NONE
hi typescriptConsoleMethod guifg=#72E7CC gui=NONE ctermfg=80 cterm=NONE
hi typescriptDOMFormProp guifg=#AEE6FC gui=NONE ctermfg=153 cterm=NONE
hi typescriptExport guifg=#55A2FF gui=NONE ctermfg=75 cterm=NONE
hi typescriptFuncCallArg guifg=#E8EEF5 gui=NONE ctermfg=255 cterm=NONE
hi typescriptFuncName guifg=#72E7CC gui=NONE ctermfg=80 cterm=NONE
hi typescriptGlobal guifg=#E8EEF5 gui=NONE ctermfg=255 cterm=NONE
hi typescriptGlobalMethod guifg=#72E7CC gui=NONE ctermfg=80 cterm=NONE
hi typescriptIdentifier guifg=#AEE6FC gui=italic ctermfg=153 cterm=italic
hi typescriptInterfaceName guifg=#FFD088 gui=NONE ctermfg=222 cterm=NONE
hi typescriptMember guifg=#AEE6FC gui=NONE ctermfg=153 cterm=NONE
hi typescriptObjectMethod guifg=#72E7CC gui=NONE ctermfg=80 cterm=NONE
hi typescriptParens guifg=#55A2FF gui=NONE ctermfg=75 cterm=NONE
hi typescriptPredefinedType guifg=#FF876D gui=NONE ctermfg=209 cterm=NONE
hi typescriptProp guifg=#AEE6FC gui=NONE ctermfg=153 cterm=NONE
hi typescriptReadonlyModifier guifg=#55A2FF gui=NONE ctermfg=75 cterm=NONE
hi typescriptRegexpString guifg=#FEF998 guibg=#252A30 gui=NONE ctermfg=228 ctermbg=235 cterm=NONE
hi typescriptStringMethod guifg=#72E7CC gui=NONE ctermfg=80 cterm=NONE
hi typescriptTypeReference guifg=#FFD088 gui=NONE ctermfg=222 cterm=NONE
hi typescriptVariable guifg=#55A2FF gui=NONE ctermfg=75 cterm=NONE
hi yamlBlockMappingKey guifg=#72E7CC gui=NONE ctermfg=80 cterm=NONE
hi yamlBool guifg=#FEF998 gui=NONE ctermfg=228 cterm=NONE
hi yamlNull guifg=#FEF998 gui=NONE ctermfg=228 cterm=NONE
hi! link markdownHeadingDelimiter markdownH1
hi! link markdownHeadingRule markdownH1
