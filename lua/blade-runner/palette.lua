-- Blade Runner palette — exact 1:1 parity with blade-runner-zed (themes/blade-runner.json)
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

  -- Pre-composited opaque tints on #141A28 (for terminals/MacVim without alpha guibg)
  diff_add_bg = "#16313A",      -- #20C8B022
  diff_del_bg = "#34172E",      -- #EE085026
  diff_change_bg = "#302D2B",   -- #F0B04020
  diff_word_add_bg = "#174046", -- #20C8B038
  diff_word_del_bg = "#4B1532", -- #EE085040
  diag_error_bg = "#2F1332",    -- #7A004E44
  diag_warn_bg = "#2F3220",     -- #8F890338
  diag_info_bg = "#162238",
  diag_hint_bg = "#1A2233",
  search_bg = "#4F422E",        -- #F0B04044
  doc_read_bg = "#163039",      -- #20C8B020
  doc_write_bg = "#372437",     -- #FF609026
  match_paren_bg = "#213553",   -- #55A2FF33
  inline_code_bg = "#152D37",   -- #20C8B01C
  heading_bg = "#152632",       -- #20C8B012
  regex_bg = "#252A30",         -- #FEF99812

  -- Rainbow bracket cycle (matches Zed accents order 1:1)
  rainbow = {
    "#55A2FF", -- depth 1: electric blue
    "#FFD088", -- depth 2: warm gold
    "#FEF998", -- depth 3: neon yellow
    "#FF5266", -- depth 4: crimson
    "#72E7CC", -- depth 5: mint teal
    "#FCEEA8", -- depth 6: soft cream
  },

  -- Terminal ANSI 0..15 (exact match to Zed terminal.ansi.*)
  ansi = {
    [0] = "#3B4658",
    [1] = "#F2245C",
    [2] = "#34BA9A",
    [3] = "#F0B040",
    [4] = "#3878D0",
    [5] = "#FF2870",
    [6] = "#20C8D0",
    [7] = "#E8EEF5",
    [8] = "#606D80",
    [9] = "#FF6488",
    [10] = "#72E7CC",
    [11] = "#F8D080",
    [12] = "#80A8D0",
    [13] = "#FF88B4",
    [14] = "#8CE6F5",
    [15] = "#FFFFFF",
  },
  -- 256-color cterm fallback mapping (used when termguicolors is disabled)
  hex_to_cterm = {
    ["#141A28"] = 234, ["#101520"] = 233, ["#1A2233"] = 235, ["#1B2335"] = 235,
    ["#303840"] = 237, ["#242C38"] = 236, ["#283242"] = 236,
    ["#E8EEF5"] = 254, ["#8090A0"] = 245, ["#606870"] = 242, ["#505860"] = 240,
    ["#404850"] = 238, ["#FFFFFF"] = 231,
    ["#72E7CC"] = 116, ["#FF83A8"] = 211, ["#FF876D"] = 209, ["#FF5266"] = 203,
    ["#FFD088"] = 222, ["#FCEEA8"] = 229, ["#FEF998"] = 228, ["#55A2FF"] = 75,
    ["#AEE6FC"] = 153,
    ["#FF2870"] = 197, ["#16335B"] = 24,  ["#1858A8"] = 25,  ["#20C8B0"] = 43,
    ["#FF6090"] = 204, ["#F0B040"] = 215, ["#EE0850"] = 197,
    ["#FF0040"] = 197, ["#EB4614"] = 202, ["#80A8D0"] = 110,
    ["#16313A"] = 23,  ["#34172E"] = 52,  ["#302D2B"] = 236, ["#174046"] = 23,
    ["#4B1532"] = 52,  ["#2F1332"] = 52,  ["#2F3220"] = 58,  ["#162238"] = 24,
    ["#4F422E"] = 58,  ["#163039"] = 23,  ["#372437"] = 53,  ["#213553"] = 24,
    ["#152D37"] = 23,  ["#152632"] = 23,  ["#252A30"] = 236,
  },
}

return M
