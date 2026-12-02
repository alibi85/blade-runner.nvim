-- Blade Runner Light palette — the daylight counterpart of lua/blade-runner/palette.lua.
-- Same keys as the dark palette; neons are darkened to reach WCAG AA (>= 4.5:1) on `bg`.
-- Run `nvim --headless -u NONE -l scripts/build.lua` after editing this file.
local M = {
  -- Surfaces & borders
  bg = "#F3F1EC",
  bg_dark = "#E9E6DF",
  bg_elevated = "#E8E6E1",
  bg_highlight = "#EAE7E1",
  border = "#C9C5BD",
  border_subtle = "#DAD6CE",
  indent = "#DDD9D1",

  -- Foregrounds
  fg = "#1A2233",
  fg_muted = "#5A6575",
  fg_dim = "#6E7782",
  fg_disabled = "#9AA0A8",
  gutter = "#A8ADB4",
  white = "#FFFFFF",

  -- Syntax inks (dark-palette hues, deepened for a light background)
  teal = "#0A735F",       -- functions, methods, headings, tags
  pink = "#C4245F",       -- keywords, control flow, imports
  coral = "#B23F1C",      -- built-in types, markdown bold
  red = "#C8103F",        -- numbers, markdown italic, special vars
  gold = "#8A5E14",       -- types, interfaces, modules, labels
  cream = "#6B5A2E",      -- strings
  yellow = "#756C00",     -- builtins, booleans, attributes, escapes, regex, inline code
  blue = "#1F5FB8",       -- operators, brackets
  ice = "#24698A",        -- properties, struct fields

  -- Semantic accents
  cursor = "#CC1256",
  selection = "#BDCCDF",  -- #1F5FB847 composited on #F3F1EC
  selection_solid = "#C9DCF5",
  accent = "#067266",     -- link URIs, git added
  link = "#C2185C",       -- link text
  amber = "#9A5A00",      -- active line number, git modified, search
  crimson = "#C40A3C",    -- git deleted, conflict

  -- Diagnostics
  error = "#C8002C",
  warning = "#B23C08",
  info = "#3D6A96",
  hint = "#5A6575",

  -- Pre-composited opaque tints on bg (for terminals/MacVim without alpha guibg)
  diff_add_bg = "#C3D6D1",      -- #06726633
  diff_del_bg = "#EBCCD0",      -- #C40A3C29
  diff_change_bg = "#E3D6C2",   -- #9A5A002E
  diff_word_add_bg = "#A6C7C2", -- #06726652
  diff_word_del_bg = "#E6B0BB", -- #C40A3C47
  diag_error_bg = "#EED4D5",    -- #C8002C1F
  diag_warn_bg = "#EBDBD1",     -- #B23C081F
  diag_info_bg = "#E1E4E3",     -- #3D6A961A
  diag_hint_bg = "#E8E6E1",
  search_bg = "#D9C3A5",        -- #9A5A004C
  doc_read_bg = "#D2DFDA",      -- #06726624
  doc_write_bg = "#ECD3D8",     -- #C2185C24
  match_paren_bg = "#C4D1E1",   -- #1F5FB838
  inline_code_bg = "#DCE4DF",   -- #0672661A
  heading_bg = "#E3E8E3",       -- #06726612
  regex_bg = "#E9E6D9",         -- #756C0014
}

-- Rainbow bracket cycle (same order as the dark palette)
M.rainbow = {
  M.blue,   -- depth 1: electric blue
  M.gold,   -- depth 2: warm gold
  M.yellow, -- depth 3: neon yellow
  M.red,    -- depth 4: crimson
  M.teal,   -- depth 5: mint teal
  M.cream,  -- depth 6: soft cream
}

-- Terminal ANSI 0..15
M.ansi = {
  [0] = M.fg,
  [1] = "#C8103F",
  [2] = "#0E7A64",
  [3] = "#946000",
  [4] = M.blue,
  [5] = "#C2125C",
  [6] = "#0A7682",
  [7] = "#D8D4CC",
  [8] = "#5E6A7D",
  [9] = "#D62A58",
  [10] = "#13876F",
  [11] = "#A56E0A",
  [12] = "#2F6CC0",
  [13] = "#C93578",
  [14] = "#0E8593",
  [15] = M.white,
}

return M
