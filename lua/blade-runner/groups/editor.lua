local M = {}

function M.get(c, opts)
  local bg = opts.transparent and "NONE" or c.bg
  local bg_dark = opts.transparent and "NONE" or c.bg_dark

  return {
    -- Core UI
    Normal = { fg = c.fg, bg = bg },
    NormalNC = { fg = c.fg, bg = bg },
    NormalFloat = { fg = c.fg, bg = c.bg_dark },
    FloatBorder = { fg = c.border, bg = c.bg_dark },
    FloatTitle = { fg = c.teal, bg = c.bg_dark, bold = true },
    EndOfBuffer = { fg = bg == "NONE" and c.indent or c.bg, bg = bg },
    NonText = { fg = c.indent },
    Whitespace = { fg = c.indent },
    SpecialKey = { fg = c.gutter },
    Conceal = { fg = c.fg_muted },

    Cursor = { fg = c.bg, bg = c.fg },
    lCursor = { fg = c.bg, bg = c.fg },
    CursorIM = { fg = c.bg, bg = c.fg },
    TermCursor = { fg = c.bg, bg = c.fg },
    TermCursorNC = { fg = c.bg, bg = c.fg_muted },
    CursorLine = { bg = c.bg_highlight },
    CursorColumn = { bg = c.bg_highlight },
    ColorColumn = { bg = c.bg_highlight },
    LineNr = { fg = c.gutter, bg = bg },
    LineNrAbove = { fg = c.gutter, bg = bg },
    LineNrBelow = { fg = c.gutter, bg = bg },
    CursorLineNr = { fg = c.cream, bg = c.bg_highlight },
    SignColumn = { fg = c.gutter, bg = bg },
    CursorLineSign = { bg = c.bg_highlight },
    FoldColumn = { fg = c.gutter, bg = bg },
    CursorLineFold = { fg = c.amber, bg = c.bg_highlight },
    Folded = { fg = c.fg_dim, bg = c.bg_highlight, italic = true },

    Visual = { bg = c.selection },
    VisualNOS = { bg = c.selection },
    Search = { fg = c.fg, bg = c.search_bg },
    CurSearch = { fg = c.white, bg = c.search_active_bg, bold = true },
    IncSearch = { fg = c.white, bg = c.selection_solid, bold = true },
    Substitute = { fg = c.bg, bg = c.pink },
    MatchParen = { fg = c.yellow, bg = c.match_paren_bg },

    StatusLine = { fg = c.fg, bg = c.bg_dark },
    StatusLineNC = { fg = c.fg_dim, bg = c.bg_dark },
    StatusLineTerm = { fg = c.fg, bg = c.bg_dark },
    StatusLineTermNC = { fg = c.fg_dim, bg = c.bg_dark },
    WinBar = { fg = c.fg_muted, bg = bg_dark },
    WinBarNC = { fg = c.fg_dim, bg = bg_dark },
    VertSplit = { fg = c.border_subtle, bg = bg },
    WinSeparator = { fg = c.border_subtle, bg = bg },
    TabLine = { fg = c.fg_muted, bg = c.bg_dark },
    TabLineFill = { fg = c.fg_muted, bg = c.bg_dark },
    TabLineSel = { fg = c.fg, bg = c.bg },

    Pmenu = { fg = c.fg, bg = c.bg_dark },
    PmenuSel = { fg = c.white, bg = c.selection_solid },
    PmenuKind = { fg = c.gold, bg = c.bg_dark },
    PmenuKindSel = { fg = c.gold, bg = c.selection_solid },
    PmenuExtra = { fg = c.fg_muted, bg = c.bg_dark },
    PmenuExtraSel = { fg = c.fg, bg = c.selection_solid },
    PmenuSbar = { bg = c.bg_dark },
    PmenuThumb = { bg = c.border },
    WildMenu = { fg = c.white, bg = c.selection_solid },

    ErrorMsg = { fg = c.error, bold = true },
    WarningMsg = { fg = c.warning },
    ModeMsg = { fg = c.teal },
    MsgArea = { fg = c.fg, bg = bg },
    MoreMsg = { fg = c.teal },
    Question = { fg = c.teal },
    Directory = { fg = c.teal },
    Title = { fg = c.teal, bold = true },
    QuickFixLine = { bg = c.bg_highlight },

    -- Diffs (pre-composited opaque tints matching Zed diff hunks)
    DiffAdd = { bg = c.diff_add_bg },
    DiffChange = { bg = c.diff_change_bg },
    DiffDelete = { fg = c.crimson, bg = c.diff_del_bg },
    DiffText = { bg = c.diff_word_add_bg },
    Added = { fg = c.teal, bg = c.diff_add_bg },
    Changed = { fg = c.gold, bg = c.diff_change_bg },
    Removed = { fg = c.red, bg = c.diff_del_bg },
    diffAdded = { fg = c.teal, bg = c.diff_add_bg },
    diffRemoved = { fg = c.red, bg = c.diff_del_bg },
    diffChanged = { fg = c.gold, bg = c.diff_change_bg },
    diffFile = { fg = c.blue },
    diffNewFile = { fg = c.teal },
    diffOldFile = { fg = c.red },
    diffLine = { fg = c.fg_muted },
    diffIndexLine = { fg = c.fg_muted },
    diffSubname = { fg = c.fg_muted },

    -- Spell
    SpellBad = { undercurl = true, sp = c.error },
    SpellCap = { undercurl = true, sp = c.warning },
    SpellLocal = { undercurl = true, sp = c.info },
    SpellRare = { undercurl = true, sp = c.hint },
  }
end

return M
