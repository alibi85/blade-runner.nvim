-- Blade Runner palette — single source of truth for Neovim, Vim 9, Ghostty, and README.
-- Run `nvim --headless -u NONE -l scripts/build.lua` after editing this file.
local M = {
  -- Surfaces & borders
  bg = "#141A28",
  bg_dark = "#101520",
  bg_elevated = "#1A2233",
  bg_highlight = "#1B2335",
  border = "#303840",
  border_subtle = "#242C38",
  indent = "#283242",

  -- Foregrounds
  fg = "#E8EEF5",
  fg_muted = "#8090A0",
  fg_dim = "#606870",
  fg_disabled = "#505860",
  gutter = "#404850",
  white = "#FFFFFF",

  -- Syntax neons
  teal = "#72E7CC",       -- functions, methods, headings, tags
  pink = "#FF83A8",       -- keywords, control flow, imports
  coral = "#FF876D",      -- built-in types, markdown bold
  red = "#FF5266",        -- numbers, markdown italic, special vars
  gold = "#FFD088",       -- types, interfaces, modules, labels
  cream = "#FCEEA8",      -- strings
  yellow = "#FEF998",     -- builtins, booleans, attributes, escapes, regex, inline code
  blue = "#55A2FF",       -- operators, brackets
  ice = "#AEE6FC",        -- properties, struct fields

  -- Semantic accents
  cursor = "#FF2870",
  selection = "#16335B",  -- #1858A866 composited on #141A28
  selection_solid = "#1858A8",
  accent = "#20C8B0",     -- link URIs, git added
  link = "#FF6090",       -- link text
  amber = "#F0B040",      -- active line number, git modified, search
  crimson = "#EE0850",    -- git deleted, conflict

  -- Diagnostics
  error = "#FF0040",
  warning = "#EB4614",
  info = "#80A8D0",
  hint = "#8090A0",

  -- Pre-composited opaque tints on bg (for terminals/MacVim without alpha guibg)
  diff_add_bg = "#16313A",      -- #20C8B022
  diff_del_bg = "#34172E",      -- #EE085026
  diff_change_bg = "#302D2B",   -- #F0B04020
  diff_word_add_bg = "#174046", -- #20C8B038
  diff_word_del_bg = "#4B1532", -- #EE085040
  diag_error_bg = "#2F1332",    -- #7A004E44
  diag_warn_bg = "#2F3220",     -- #8F890338
  diag_info_bg = "#162238",
  diag_hint_bg = "#1A2233",
  search_bg = "#333C4B",        -- #8090A04A
  search_active_bg = "#16335B", -- #1858A866 (native selection)
  doc_read_bg = "#163039",      -- #20C8B020
  doc_write_bg = "#372437",     -- #FF609026
  match_paren_bg = "#213553",   -- #55A2FF33
  inline_code_bg = "#152D37",   -- #20C8B01C
  heading_bg = "#152632",       -- #20C8B012
  regex_bg = "#252A30",         -- #FEF99812
}

-- Rainbow bracket cycle (matches Zed accents order 1:1)
M.rainbow = {
  M.blue,   -- depth 1: electric blue
  M.gold,   -- depth 2: warm gold
  M.yellow, -- depth 3: neon yellow
  M.red,    -- depth 4: crimson
  M.teal,   -- depth 5: mint teal
  M.cream,  -- depth 6: soft cream
}

-- Terminal ANSI 0..15 (deep normal row, luminous syntax bright row)
M.ansi = {
  [0] = "#3B4658",
  [1] = "#F2245C",
  [2] = "#34BA9A",
  [3] = M.gold,
  [4] = "#3878D0",
  [5] = M.cursor,
  [6] = "#1DB6BD",
  [7] = M.fg,
  [8] = M.fg_dim,
  [9] = M.coral,
  [10] = M.teal,
  [11] = M.yellow,
  [12] = "#62C8FF",
  [13] = M.pink,
  [14] = "#84F9FC",
  [15] = M.white,
}

return M
