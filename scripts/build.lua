#!/usr/bin/env lua
-- Generate derived theme artifacts from lua/blade-runner/palette.lua.
-- Usage: nvim --headless -u NONE -l scripts/build.lua

local function repo_root()
  local src = debug.getinfo(1, "S").source
  if src:sub(1, 1) == "@" then
    src = src:sub(2)
  end
  local dir = src:match("^(.*)[/\\]scripts[/\\]build%.lua$")
  if dir and dir ~= "" then
    return dir
  end
  return "."
end

local ROOT = repo_root()
package.path = ROOT .. "/lua/?.lua;" .. ROOT .. "/lua/?/init.lua;" .. package.path

local palette = require("blade-runner.palette")
local util = require("blade-runner.util")

local function read_file(rel)
  local path = ROOT .. "/" .. rel
  local f, err = io.open(path, "r")
  if not f then
    error("failed to read " .. path .. ": " .. tostring(err))
  end
  local data = f:read("*a")
  f:close()
  return data
end

local function write_file(rel, content)
  local path = ROOT .. "/" .. rel
  local dir = path:match("^(.*)[/\\][^/\\]+$")
  if dir and vim and vim.fn then
    vim.fn.mkdir(dir, "p")
  end
  local f, err = io.open(path, "w")
  if not f then
    error("failed to write " .. path .. ": " .. tostring(err))
  end
  f:write(content)
  f:close()
end

local function replace_block(text, begin_marker, end_marker, replacement)
  local s = text:find(begin_marker, 1, true)
  if not s then
    error("missing marker: " .. begin_marker)
  end
  local end_begin = s + #begin_marker - 1
  local e = text:find(end_marker, end_begin + 1, true)
  if not e then
    error("missing marker: " .. end_marker)
  end
  return text:sub(1, end_begin) .. "\n" .. replacement .. "\n" .. text:sub(e)
end

local function sorted_keys(tbl)
  local keys = {}
  for k in pairs(tbl) do
    keys[#keys + 1] = k
  end
  table.sort(keys)
  return keys
end

local function hex_to_rgb(hex)
  local r, g, b = hex:match("^#(%x%x)(%x%x)(%x%x)$")
  if not r then
    error("invalid hex color: " .. tostring(hex))
  end
  return tonumber(r, 16) / 255.0, tonumber(g, 16) / 255.0, tonumber(b, 16) / 255.0
end

local function vec3_srgb(hex)
  local r, g, b = hex_to_rgb(hex)
  return string.format("vec3(%.5f, %.5f, %.5f)", r, g, b)
end

-- 1. colors/blade-runner.vim (dual-purpose Neovim shim + Vim 9 colorscheme)
local GUI_ATTRS = { "bold", "italic", "underline", "undercurl", "strikethrough", "reverse" }

local function format_vim_hi(name, spec)
  if spec.link then
    return string.format("hi! link %s %s", name, spec.link)
  end

  local parts = { "hi", name }

  if spec.fg then
    parts[#parts + 1] = "guifg=" .. spec.fg
  end
  if spec.bg then
    parts[#parts + 1] = "guibg=" .. spec.bg
  end
  if spec.sp then
    parts[#parts + 1] = "guisp=" .. spec.sp
  end

  local gui_list = {}
  local cterm_list = {}
  local cterm_seen = {}
  for _, attr in ipairs(GUI_ATTRS) do
    if spec[attr] then
      gui_list[#gui_list + 1] = attr
      if attr ~= "strikethrough" then
        local ca = (attr == "undercurl") and "underline" or attr
        if not cterm_seen[ca] then
          cterm_seen[ca] = true
          cterm_list[#cterm_list + 1] = ca
        end
      end
    end
  end
  parts[#parts + 1] = "gui=" .. (#gui_list > 0 and table.concat(gui_list, ",") or "NONE")

  local ctermfg = spec.ctermfg
  if not ctermfg and spec.fg then
    ctermfg = spec.fg == "NONE" and "NONE" or util.hex_to_cterm(spec.fg)
  elseif not ctermfg and spec.sp then
    ctermfg = util.hex_to_cterm(spec.sp)
  end
  if ctermfg then
    parts[#parts + 1] = "ctermfg=" .. tostring(ctermfg)
  end

  local ctermbg = spec.ctermbg
  if not ctermbg and spec.bg then
    ctermbg = spec.bg == "NONE" and "NONE" or util.hex_to_cterm(spec.bg)
  end
  if ctermbg then
    parts[#parts + 1] = "ctermbg=" .. tostring(ctermbg)
  end

  parts[#parts + 1] = "cterm=" .. (#cterm_list > 0 and table.concat(cterm_list, ",") or "NONE")

  return table.concat(parts, " ")
end

local function build_vim_colorscheme()
  local lines = {
    '" Blade Runner colorscheme for Neovim and MacVim / Vim 9',
    '" Generated from lua/blade-runner/palette.lua by scripts/build.lua — do not edit by hand.',
    "",
    "if has('nvim')",
    '  lua require("blade-runner").load()',
    "  finish",
    "endif",
    "",
    "hi clear",
    "if exists('syntax_on')",
    "  syntax reset",
    "endif",
    "",
    "set background=dark",
    "let g:colors_name = 'blade-runner'",
    "",
  }

  local ansi_items = {}
  for i = 0, 15 do
    ansi_items[#ansi_items + 1] = "'" .. palette.ansi[i] .. "'"
  end
  -- Single line: avoids Vi-compatible E10 on backslash line continuations.
  lines[#lines + 1] = "let g:terminal_ansi_colors = [" .. table.concat(ansi_items, ", ") .. "]"

  local sections = {
    { title = "Editor UI", mod = "blade-runner.groups.editor" },
    { title = "Standard Syntax", mod = "blade-runner.groups.syntax" },
    { title = "Filetypes", mod = "blade-runner.groups.filetypes" },
  }

  for _, sec in ipairs(sections) do
    local groups = require(sec.mod).get(palette, {})
    local direct, links = {}, {}
    for _, name in ipairs(sorted_keys(groups)) do
      local spec = groups[name]
      if spec.link then
        links[#links + 1] = format_vim_hi(name, spec)
      else
        direct[#direct + 1] = format_vim_hi(name, spec)
      end
    end

    lines[#lines + 1] = ""
    lines[#lines + 1] = '" ' .. sec.title
    for _, l in ipairs(direct) do
      lines[#lines + 1] = l
    end
    for _, l in ipairs(links) do
      lines[#lines + 1] = l
    end
  end

  lines[#lines + 1] = ""
  write_file("colors/blade-runner.vim", table.concat(lines, "\n"))
end

-- 2. after/syntax/python.vim
local function build_after_python()
  local y = palette.yellow
  local y_cterm = util.hex_to_cterm(y)
  local lines = {
    '" Generated from lua/blade-runner/palette.lua by scripts/build.lua — do not edit by hand.',
    "if get(g:, 'colors_name', '') !=# 'blade-runner'",
    "  finish",
    "endif",
    "",
    '" Built-in syntax/python.vim runs `hi! def link pythonBoolean Function` and',
    '" `hi! def link pythonConstant Function`, overriding colorscheme definitions.',
    "hi! link pythonBoolean NONE",
    "hi! link pythonConstant NONE",
    string.format("hi pythonBoolean guifg=%s gui=NONE ctermfg=%d cterm=NONE", y, y_cterm),
    string.format("hi pythonConstant guifg=%s gui=NONE ctermfg=%d cterm=NONE", y, y_cterm),
    "",
  }
  write_file("after/syntax/python.vim", table.concat(lines, "\n"))
end

-- 3. extras/ghostty/blade-runner
local function build_ghostty_theme()
  local lines = {
    "# Blade Runner for Ghostty",
    "# Generated from lua/blade-runner/palette.lua by scripts/build.lua — do not edit by hand.",
    "",
    "background = " .. palette.bg,
    "foreground = " .. palette.fg,
    "cursor-color = " .. palette.fg,
    "cursor-text = " .. palette.bg,
    "selection-background = " .. palette.selection_solid,
    "selection-foreground = " .. palette.fg,
    "",
  }
  for i = 0, 15 do
    lines[#lines + 1] = string.format("palette = %d=%s", i, palette.ansi[i])
  end
  lines[#lines + 1] = ""
  write_file("extras/ghostty/blade-runner", table.concat(lines, "\n"))
end

-- 4. extras/ghostty/blade-runner-bloom.glsl (constants block)
local function srgb_to_linear_ch(c)
  if c <= 0.04045 then
    return c / 12.92
  end
  return ((c + 0.055) / 1.055) ^ 2.4
end

local function vec3_linear(hex)
  local r, g, b = hex_to_rgb(hex)
  return string.format("vec3(%.6f, %.6f, %.6f)", srgb_to_linear_ch(r), srgb_to_linear_ch(g), srgb_to_linear_ch(b))
end

local function vec4_linear_ray(hex_tgt, hex_bg)
  local tr, tg, tb = hex_to_rgb(hex_tgt)
  local br, bg, bb = hex_to_rgb(hex_bg)
  local dr = srgb_to_linear_ch(tr) - srgb_to_linear_ch(br)
  local dg = srgb_to_linear_ch(tg) - srgb_to_linear_ch(bg)
  local db = srgb_to_linear_ch(tb) - srgb_to_linear_ch(bb)
  local inv2 = 1.0 / (dr * dr + dg * dg + db * db)
  return string.format("vec4(%.6f, %.6f, %.6f, %.6f)", dr, dg, db, inv2)
end

local function vec4_ray(hex_tgt, hex_bg, squared)
  local tr, tg, tb = hex_to_rgb(hex_tgt)
  local br, bg, bb = hex_to_rgb(hex_bg)
  if squared then
    tr, tg, tb = tr * tr, tg * tg, tb * tb
    br, bg, bb = br * br, bg * bg, bb * bb
  end
  local dr, dg, db = tr - br, tg - bg, tb - bb
  local inv = 1.0 / (dr * dr + dg * dg + db * db)
  return string.format("vec4(%.6f, %.6f, %.6f, %.6f)", dr, dg, db, inv)
end

local function build_bloom_shader()
  local surfaces_primary = {
    { "BG0", palette.bg, "editor background" },
    { "BG1", palette.bg_highlight, "cursorline / active line" },
    { "BG_DARK", palette.bg_dark, "statusline / dark panel" },
    { "BG_SEL", palette.selection, "visual selection surface" },
  }
  local surfaces_tinted = {
    { "BG2", palette.inline_code_bg, "inline code / subtle cyan tint" },
    { "BG_HEADING", palette.heading_bg, "markdown heading / info tint" },
    { "BG_REGEX", palette.regex_bg, "regexp span tint" },
    { "BG_DIFF_ADD", palette.diff_add_bg, "diff add / doc read" },
    { "BG_DIFF_DEL", palette.diff_del_bg, "diff delete" },
    { "BG_DIFF_CHG", palette.diff_change_bg, "diff change" },
    { "BG_DIFF_WA", palette.diff_word_add_bg, "diff word add / DiffText" },
    { "BG_DIFF_WD", palette.diff_word_del_bg, "diff word delete" },
    { "BG_DIAG_ERR", palette.diag_error_bg, "diagnostic error virtual text bg" },
    { "BG_DIAG_WRN", palette.diag_warn_bg, "diagnostic warning virtual text bg" },
    { "BG_SELECT", palette.selection, "visual selection tint" },
    { "BG_SEARCH", palette.search_bg, "search highlight tint" },
    { "BG_SEARCH_ACT", palette.search_active_bg, "active search highlight tint" },
    { "BG_DOC_WRT", palette.doc_write_bg, "LspReferenceWrite tint" },
    { "BG_MPAREN", palette.match_paren_bg, "MatchParen / active parameter tint" },
  }
  -- Ordered by RGB hue sector relative to BG0:
  -- [0..2] Teal/Green/Cyan, [3] Blue, [4..6] Yellow/Gold/Amber, [7..8] Coral/Warn, [9..15] Pink/Red/Magenta
  -- Fields: { name, coreHex, haloHex, tol, outerGain, outerSigma2x, moatK, comment }
  -- Calibrated to meslo-glow v0.2.1 (24ppem = 12pt @2x Retina) with linear-compensated Halo Colors.
  local SIGMA_V = 8.20
  local glowing_tokens = {
    { "C_TEAL",    palette.teal,     "#65FFBC", 0.048, 1.045, 8.40, 2.25, "functions / methods / headings (Widest)" },
    { "C_GRN",     palette.ansi[2],  "#2CFFA2", 0.048, 1.045, 8.40, 2.25, "ANSI green (Widest)" },
    { "C_CYN",     palette.ansi[6],  "#1AFFE8", 0.048, 1.045, 8.40, 2.25, "ANSI cyan (Widest)" },
    { "C_BLUE",    palette.blue,     "#4299FF", 0.048, 0.295, 4.56, 1.80, "operators / brackets (Shimmer)" },
    { "C_YELLOW",  palette.yellow,   "#FFEB6D", 0.036, 0.730, 8.04, 2.65, "builtins / booleans / attributes / escapes (Strong)" },
    { "C_GOLD",    palette.gold,     "#FFB85F", 0.045, 0.575, 7.08, 2.80, "types / interfaces (Balanced)" },
    { "C_AMBER",   palette.amber,    "#FF9D31", 0.045, 0.575, 7.08, 2.80, "ANSI yellow / active line nr (Balanced)" },
    { "C_CORAL",   palette.coral,    "#FF664A", 0.048, 0.730, 8.04, 2.65, "built-in types / bold (Strong)" },
    { "C_WARN",    palette.warning,  "#FF3123", 0.048, 0.730, 8.04, 2.65, "diagnostic warning (Strong)" },
    { "C_PINK",    palette.pink,     "#FF627B", 0.045, 0.730, 8.04, 2.65, "keywords (Strong)" },
    { "C_BRTMAG",  palette.ansi[13], "#FF627B", 0.045, 0.730, 8.04, 2.65, "ANSI bright magenta (Strong)" },
    { "C_RED",     palette.red,      "#FF3745", 0.048, 0.730, 8.04, 2.65, "numbers / italic / crimson (Strong)" },
    { "C_ANSIRED", palette.ansi[1],  "#FF1D40", 0.048, 0.730, 8.04, 2.65, "ANSI red (Strong)" },
    { "C_BRTRED",  palette.ansi[9],  "#FF664A", 0.026, 0.730, 8.04, 2.65, "ANSI bright red (Strong; tol=0.026 keeps #FF6090 crisp)" },
    { "C_CURSOR",  palette.cursor,   "#FF1F4C", 0.048, 0.730, 8.04, 2.65, "cursor / ANSI magenta (Strong)" },
    { "C_ERR",     palette.error,    "#FF1530", 0.048, 0.730, 8.04, 2.65, "diagnostic error (Strong)" },
  }

  local lines = {
    "// Primary Blade Runner canvas surfaces (used for strict theme-locking)",
  }
  for _, item in ipairs(surfaces_primary) do
    lines[#lines + 1] = string.format("const vec3 %-7s = %s; // %s %s", item[1], vec3_srgb(item[2]), item[2], item[3])
  end
  for _, item in ipairs({ surfaces_primary[1], surfaces_primary[2], surfaces_primary[4] }) do
    lines[#lines + 1] = string.format("const vec3 %-7s = %s; // %s linear %s", item[1] .. "_LIN", vec3_linear(item[2]), item[2], item[3])
  end
  lines[#lines + 1] = "const vec3 BG0_SQ  = BG0 * BG0;"
  lines[#lines + 1] = "const vec3 BG1_SQ  = BG1 * BG1;"
  lines[#lines + 1] = "const vec3 BG_SEL_SQ = BG_SEL * BG_SEL;"
  lines[#lines + 1] = ""
  lines[#lines + 1] = "// Tinted Blade Runner surfaces (excluded from glyph classification)"
  lines[#lines + 1] = string.format("const int NUM_TINTED_SURFS = %d;", #surfaces_tinted)
  lines[#lines + 1] = string.format("const vec3 TINTED_SURFS[%d] = vec3[%d](", #surfaces_tinted, #surfaces_tinted)
  for i, item in ipairs(surfaces_tinted) do
    local comma = (i < #surfaces_tinted) and "," or ""
    lines[#lines + 1] = string.format("    %s%s // %-11s %s %s", vec3_srgb(item[2]), comma, item[1], item[2], item[3])
  end
  lines[#lines + 1] = ");"
  lines[#lines + 1] = ""
  lines[#lines + 1] = "// Glowing Blade Runner tokens ordered by RGB hue sector relative to BG0 (emitted Halo Colors):"
  lines[#lines + 1] = "// [0..2] Teal/Green/Cyan, [3] Blue, [4..6] Yellow/Gold/Amber, [7..8] Coral/Warn, [9..15] Pink/Red/Magenta"
  lines[#lines + 1] = string.format("const vec3 TOK_RGB[%d] = vec3[%d](", #glowing_tokens, #glowing_tokens)
  for i, item in ipairs(glowing_tokens) do
    local comma = (i < #glowing_tokens) and "," or ""
    lines[#lines + 1] = string.format("    %s%s // %-9s %s halo %s %s", vec3_srgb(item[3]), comma, item[1], item[2], item[3], item[8])
  end
  lines[#lines + 1] = ");"
  lines[#lines + 1] = ""
  lines[#lines + 1] = "// Per-token bloom params: x=tol, y=gain/(2*pi*s^2), z=-0.5/s^2, w=moatK (folded at compile time)"
  lines[#lines + 1] = string.format("const vec4 TOK_PARM[%d] = vec4[%d](", #glowing_tokens, #glowing_tokens)
  for i, item in ipairs(glowing_tokens) do
    local comma = (i < #glowing_tokens) and "," or ""
    lines[#lines + 1] = string.format(
      "    vec4(%.3f, %.3f / (TWO_PI * (%.2f * BLOOM_SCALE) * (%.2f * BLOOM_SCALE)), -0.5 / ((%.2f * BLOOM_SCALE) * (%.2f * BLOOM_SCALE)), %.2f)%s // %s",
      item[4], item[5], item[6], item[6], item[6], item[6], item[7], comma, item[1]
    )
  end
  lines[#lines + 1] = ");"
  lines[#lines + 1] = ""
  lines[#lines + 1] = "// Precomputed horizontal pass weight: 2 * gain/(2*pi*s^2) * (s / SIGMA_V), folded at compile time"
  lines[#lines + 1] = string.format("const float TOK_HGAIN[%d] = float[%d](", #glowing_tokens, #glowing_tokens)
  for i, item in ipairs(glowing_tokens) do
    local comma = (i < #glowing_tokens) and "," or ""
    lines[#lines + 1] = string.format(
      "    2.0 * (%.3f / (TWO_PI * (%.2f * BLOOM_SCALE) * (%.2f * BLOOM_SCALE))) * (%.2f / %.2f)%s // %s",
      item[5], item[6], item[6], item[6], SIGMA_V, comma, item[1]
    )
  end
  lines[#lines + 1] = ");"
  lines[#lines + 1] = ""
  lines[#lines + 1] = "// Precomputed ray vectors (tgt - bg) and inverse squared length (zero runtime divisions)"
  local ray_specs = {
    { "DS0", palette.bg, false },
    { "DL0", palette.bg, true },
    { "DS1", palette.bg_highlight, false },
    { "DL1", palette.bg_highlight, true },
    { "DS_SEL", palette.selection, false },
    { "DL_SEL", palette.selection, true },
  }
  for _, spec in ipairs(ray_specs) do
    lines[#lines + 1] = string.format("const vec4 %s[%d] = vec4[%d](", spec[1], #glowing_tokens, #glowing_tokens)
    for i, item in ipairs(glowing_tokens) do
      local comma = (i < #glowing_tokens) and "," or ""
      lines[#lines + 1] = string.format("    %s%s", vec4_ray(item[2], spec[2], spec[3]), comma)
    end
    lines[#lines + 1] = ");"
  end
  for _, spec in ipairs({ { "DLIN0", palette.bg }, { "DLIN1", palette.bg_highlight }, { "DLIN_SEL", palette.selection } }) do
    lines[#lines + 1] = string.format("const vec4 %s[%d] = vec4[%d](", spec[1], #glowing_tokens, #glowing_tokens)
    for i, item in ipairs(glowing_tokens) do
      local comma = (i < #glowing_tokens) and "," or ""
      lines[#lines + 1] = string.format("    %s%s", vec4_linear_ray(item[2], spec[2]), comma)
    end
    lines[#lines + 1] = ");"
  end

  local lines_v = {}
  local skip_array = false
  for _, l in ipairs(lines) do
    if l:find("^// Glowing Blade Runner tokens")
      or l:find("^// %[0%.%.2%] Teal")
      or l:find("^// Precomputed horizontal pass weight")
    then
      -- keep only in -h (Pass 2 does not emit horizontal weights or RGB table)
    elseif l:find("^const vec3 TOK_RGB%[")
      or l:find("^const float TOK_HGAIN%[")
    then
      skip_array = true
    elseif skip_array then
      if l == ");" then
        skip_array = false
      end
    else
      lines_v[#lines_v + 1] = l
    end
  end
  -- Collapse any consecutive blank lines created by omitting -h-only tables
  local cleaned_v = {}
  for _, l in ipairs(lines_v) do
    if not (l == "" and cleaned_v[#cleaned_v] == "") then
      cleaned_v[#cleaned_v + 1] = l
    end
  end
  lines_v = cleaned_v

  local block_h = table.concat(lines, "\n")
  local block_v = table.concat(lines_v, "\n")
  for _, pair in ipairs({
    { "extras/ghostty/blade-runner-bloom-h.glsl", block_h },
    { "extras/ghostty/blade-runner-bloom-v.glsl", block_v },
  }) do
    local src = read_file(pair[1])
    local updated = replace_block(
      src,
      "// BEGIN GENERATED PALETTE — do not edit by hand; run scripts/build.lua",
      "// END GENERATED PALETTE",
      pair[2]
    )
    write_file(pair[1], updated)
  end
end

-- 5. README.md (Syntax Palette table)
local function build_readme_palette()
  local rows = {
    { "Background", "background.svg", "Background " .. palette.bg, palette.bg },
    { "Function / Method", "function.svg", "render() no glow vs glow", palette.teal },
    { "Keyword", "keyword.svg", "return no glow vs glow", palette.pink },
    { "Built-in Type", "builtin.svg", "string no glow vs glow", palette.coral },
    { "Number", "number.svg", "2019 no glow vs glow", palette.red },
    { "Type / Interface", "type.svg", "Tyrell no glow vs glow", palette.gold },
    { "String", "string.svg", "SELECT string", palette.cream },
    { "Attribute / Constant", "attribute.svg", "@inline no glow vs glow", palette.yellow },
    { "Operator / Bracket", "operator.svg", ":= { } no glow vs glow", palette.blue },
    { "Property / Field", "property.svg", ".nexus", palette.ice },
    { "Foreground / Var", "foreground.svg", "deckard", palette.fg },
    { "Comment", "comment.svg", "// note", palette.fg_dim },
    { "Link Text", "link-text.svg", "[docs]", palette.link },
    { "Link URI", "link-uri.svg", "zed.dev", palette.accent },
  }

  local lines = {
    "| Scope | No Glow / Glow | HEX |",
    "| --- | :---: | --- |",
  }
  for _, r in ipairs(rows) do
    lines[#lines + 1] = string.format(
      '| %s | <img src="assets/palette/%s" alt="%s" width="198" height="32"> | `%s` |',
      r[1], r[2], r[3], r[4]
    )
  end

  local src = read_file("README.md")
  local updated = replace_block(
    src,
    "<!-- BEGIN GENERATED PALETTE -->",
    "<!-- END GENERATED PALETTE -->",
    table.concat(lines, "\n")
  )
  write_file("README.md", updated)
end

-- 6. Companion extras (terminals, multiplexers, CLI/TUI tools, editors)
local function build_extras()
  dofile(ROOT .. "/scripts/extras/terminals.lua").build(palette, ROOT)
  dofile(ROOT .. "/scripts/extras/cli.lua").build(palette, write_file)
  dofile(ROOT .. "/scripts/extras/editors.lua").build(palette, ROOT)
end

build_vim_colorscheme()
build_after_python()
build_ghostty_theme()
build_bloom_shader()
build_readme_palette()
build_extras()
