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
local palette_light = require("blade-runner.light.palette")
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

local VIM_VARIANTS = {
  dark = {
    palette = palette,
    file = "colors/blade-runner.vim",
    title = "Blade Runner colorscheme for Neovim and MacVim / Vim 9",
    source = "lua/blade-runner/palette.lua",
    load = 'require("blade-runner").load()',
    background = "dark",
    name = "blade-runner",
  },
  light = {
    palette = palette_light,
    file = "colors/blade-runner-light.vim",
    title = "Blade Runner Light colorscheme for Neovim and MacVim / Vim 9",
    source = "lua/blade-runner/light/palette.lua",
    load = 'require("blade-runner").load("light")',
    background = "light",
    name = "blade-runner-light",
  },
}

local function build_vim_colorscheme(v)
  local palette = v.palette
  local lines = {
    '" ' .. v.title,
    '" Generated from ' .. v.source .. ' by scripts/build.lua — do not edit by hand.',
    "",
    "if has('nvim')",
    "  lua " .. v.load,
    "  finish",
    "endif",
    "",
    "hi clear",
    "if exists('syntax_on')",
    "  syntax reset",
    "endif",
    "",
    "set background=" .. v.background,
    "let g:colors_name = '" .. v.name .. "'",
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
  write_file(v.file, table.concat(lines, "\n"))
end

-- 2. after/syntax/python.vim
local function build_after_python()
  local function hi_lines(y, indent)
    local y_cterm = util.hex_to_cterm(y)
    return {
      indent .. string.format("hi pythonBoolean guifg=%s gui=NONE ctermfg=%d cterm=NONE", y, y_cterm),
      indent .. string.format("hi pythonConstant guifg=%s gui=NONE ctermfg=%d cterm=NONE", y, y_cterm),
    }
  end
  local dark = hi_lines(palette.yellow, "  ")
  local light = hi_lines(palette_light.yellow, "  ")
  local lines = {
    '" Generated from lua/blade-runner/palette.lua and lua/blade-runner/light/palette.lua',
    '" by scripts/build.lua — do not edit by hand.',
    "let s:name = get(g:, 'colors_name', '')",
    "if s:name !=# 'blade-runner' && s:name !=# 'blade-runner-light'",
    "  finish",
    "endif",
    "",
    '" Built-in syntax/python.vim runs `hi! def link pythonBoolean Function` and',
    '" `hi! def link pythonConstant Function`, overriding colorscheme definitions.',
    "hi! link pythonBoolean NONE",
    "hi! link pythonConstant NONE",
    "if s:name ==# 'blade-runner-light'",
    light[1],
    light[2],
    "else",
    dark[1],
    dark[2],
    "endif",
    "",
  }
  write_file("after/syntax/python.vim", table.concat(lines, "\n"))
end

-- 3. extras/ghostty/blade-runner
local function build_ghostty_theme(palette, file, title, source)
  local lines = {
    "# " .. title,
    "# Generated from " .. source .. " by scripts/build.lua — do not edit by hand.",
    "",
    "background = " .. palette.bg,
    "foreground = " .. palette.fg,
    "cursor-color = " .. palette.cursor,
    "cursor-text = " .. palette.bg,
    "selection-background = " .. palette.selection_solid,
    "selection-foreground = " .. palette.fg,
    "",
  }
  for i = 0, 15 do
    lines[#lines + 1] = string.format("palette = %d=%s", i, palette.ansi[i])
  end
  lines[#lines + 1] = ""
  write_file(file, table.concat(lines, "\n"))
end

-- 4. extras/ghostty/blade-runner-bloom.glsl (constants block)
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
    { "BG_DOC_WRT", palette.doc_write_bg, "LspReferenceWrite tint" },
    { "BG_MPAREN", palette.match_paren_bg, "MatchParen / active parameter tint" },
  }
  -- Ordered by RGB hue sector relative to BG0:
  -- [0..2] Teal/Green/Cyan, [3] Blue, [4..6] Yellow/Gold/Amber, [7..8] Coral/Warn, [9..15] Pink/Red/Magenta
  -- Fields: { name, hex, tol, outerGain, outerSigma2x, moatK, comment }
  local glowing_tokens = {
    { "C_TEAL",    palette.teal,     0.048, 1.60, 12.00, 1.55, "functions / methods / headings (Widest 490)" },
    { "C_GRN",     palette.ansi[2],  0.048, 1.60, 12.00, 1.55, "ANSI green (Widest 490)" },
    { "C_CYN",     palette.ansi[6],  0.048, 1.55, 12.00, 1.55, "ANSI cyan (Widest 490)" },
    { "C_BLUE",    palette.blue,     0.048, 0.32,  5.76, 1.45, "operators / brackets (Shimmer 460)" },
    { "C_YELLOW",  palette.yellow,   0.036, 1.05, 10.80, 1.90, "builtins / booleans / attributes / escapes (Strong 475)" },
    { "C_GOLD",    palette.gold,     0.045, 0.85, 10.08, 2.10, "types / interfaces (Balanced 470)" },
    { "C_AMBER",   palette.amber,    0.045, 0.82, 10.08, 2.10, "ANSI yellow / active line nr (Balanced 470)" },
    { "C_CORAL",   palette.coral,    0.048, 1.10, 11.04, 1.90, "built-in types / bold (Strong 475)" },
    { "C_WARN",    palette.warning,  0.048, 1.00, 10.50, 1.90, "diagnostic warning (Strong 475)" },
    { "C_PINK",    palette.pink,     0.045, 1.15, 11.04, 1.85, "keywords (Strong 475)" },
    { "C_BRTMAG",  palette.ansi[13], 0.045, 1.15, 11.04, 1.85, "ANSI bright magenta (Strong 475)" },
    { "C_RED",     palette.red,      0.048, 1.10, 11.04, 1.90, "numbers / italic / crimson (Strong 475)" },
    { "C_ANSIRED", palette.ansi[1],  0.048, 1.10, 11.04, 1.90, "ANSI red (Strong 475)" },
    { "C_BRTRED",  palette.ansi[9],  0.026, 1.10, 11.04, 1.90, "ANSI bright red (Strong 475; tol=0.026 keeps #FF6090 crisp)" },
    { "C_CURSOR",  palette.cursor,   0.048, 1.05, 10.50, 1.85, "cursor / ANSI magenta (Strong 475)" },
    { "C_ERR",     palette.error,    0.048, 1.05, 10.50, 1.85, "diagnostic error (Strong 475)" },
  }

  local lines = {
    "// Primary Blade Runner canvas surfaces (used for strict theme-locking)",
  }
  for _, item in ipairs(surfaces_primary) do
    lines[#lines + 1] = string.format("const vec3 %-7s = %s; // %s %s", item[1], vec3_srgb(item[2]), item[2], item[3])
  end
  lines[#lines + 1] = "const vec3 BG0_SQ  = BG0 * BG0;"
  lines[#lines + 1] = "const vec3 BG1_SQ  = BG1 * BG1;"
  lines[#lines + 1] = ""
  lines[#lines + 1] = "// Tinted Blade Runner surfaces (excluded from glyph classification)"
  lines[#lines + 1] = string.format("const vec3 TINTED_SURFS[%d] = vec3[%d](", #surfaces_tinted, #surfaces_tinted)
  for i, item in ipairs(surfaces_tinted) do
    local comma = (i < #surfaces_tinted) and "," or ""
    lines[#lines + 1] = string.format("    %s%s // %-11s %s %s", vec3_srgb(item[2]), comma, item[1], item[2], item[3])
  end
  lines[#lines + 1] = ");"
  lines[#lines + 1] = ""
  lines[#lines + 1] = "// Glowing Blade Runner tokens ordered by RGB hue sector relative to BG0:"
  lines[#lines + 1] = "// [0..2] Teal/Green/Cyan, [3] Blue, [4..6] Yellow/Gold/Amber, [7..8] Coral/Warn, [9..15] Pink/Red/Magenta"
  lines[#lines + 1] = string.format("const vec3 TOK_RGB[%d] = vec3[%d](", #glowing_tokens, #glowing_tokens)
  for i, item in ipairs(glowing_tokens) do
    local comma = (i < #glowing_tokens) and "," or ""
    lines[#lines + 1] = string.format("    %s%s // %-9s %s %s", vec3_srgb(item[2]), comma, item[1], item[2], item[7])
  end
  lines[#lines + 1] = ");"
  lines[#lines + 1] = ""
  lines[#lines + 1] = "// Per-token bloom params: x=tol, y=gain/(2*pi*s^2), z=-0.5/s^2, w=moatK (folded at compile time)"
  lines[#lines + 1] = string.format("const vec4 TOK_PARM[%d] = vec4[%d](", #glowing_tokens, #glowing_tokens)
  for i, item in ipairs(glowing_tokens) do
    local comma = (i < #glowing_tokens) and "," or ""
    lines[#lines + 1] = string.format(
      "    vec4(%.3f, %.2f / (TWO_PI * (%.2f * BLOOM_SCALE) * (%.2f * BLOOM_SCALE)), -0.5 / ((%.2f * BLOOM_SCALE) * (%.2f * BLOOM_SCALE)), %.2f)%s // %s",
      item[3], item[4], item[5], item[5], item[5], item[5], item[6], comma, item[1]
    )
  end
  lines[#lines + 1] = ");"
  lines[#lines + 1] = ""
  lines[#lines + 1] = "// Precomputed horizontal pass weight: 2 * gain/(2*pi*s^2) * (s / SIGMA_V), folded at compile time"
  lines[#lines + 1] = string.format("const float TOK_HGAIN[%d] = float[%d](", #glowing_tokens, #glowing_tokens)
  for i, item in ipairs(glowing_tokens) do
    local comma = (i < #glowing_tokens) and "," or ""
    lines[#lines + 1] = string.format(
      "    2.0 * (%.2f / (TWO_PI * (%.2f * BLOOM_SCALE) * (%.2f * BLOOM_SCALE))) * (%.2f / 11.10)%s // %s",
      item[4], item[5], item[5], item[5], comma, item[1]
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
  }
  for _, spec in ipairs(ray_specs) do
    lines[#lines + 1] = string.format("const vec4 %s[%d] = vec4[%d](", spec[1], #glowing_tokens, #glowing_tokens)
    for i, item in ipairs(glowing_tokens) do
      local comma = (i < #glowing_tokens) and "," or ""
      lines[#lines + 1] = string.format("    %s%s", vec4_ray(item[2], spec[2], spec[3]), comma)
    end
    lines[#lines + 1] = ");"
  end

  local lines_v = {}
  local skip_array = false
  for _, l in ipairs(lines) do
    if l:find("^// Glowing Blade Runner tokens")
      or l:find("^// %[0%.%.2%] Teal")
      or l:find("^// Precomputed horizontal pass weight")
      or l:find("^const vec3 BG0_SQ")
      or l:find("^const vec3 BG1_SQ")
    then
      -- keep only in -h (Pass 2 moat uses sRGB-bilinear rays only)
    elseif l:find("^const vec3 TOK_RGB%[")
      or l:find("^const float TOK_HGAIN%[")
      or l:find("^const vec4 DL0%[")
      or l:find("^const vec4 DL1%[")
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

-- 4b. extras/ghostty/blade-runner-light-bloom.glsl (canvas constants)
local function build_light_bloom_shader()
  local consts = {
    { "BG0", palette_light.bg, "bg" },
    { "BG1", palette_light.bg_highlight, "bg_highlight" },
    { "BG_DARK", palette_light.bg_dark, "bg_dark" },
  }
  local lines = {}
  for _, c in ipairs(consts) do
    lines[#lines + 1] = string.format("const vec3 %s = %s; // %s %s", c[1], vec3_srgb(c[2]), c[2], c[3])
  end
  local file = "extras/ghostty/blade-runner-light-bloom.glsl"
  write_file(file, replace_block(
    read_file(file),
    "// BEGIN GENERATED PALETTE — do not edit by hand; run scripts/build.lua",
    "// END GENERATED PALETTE",
    table.concat(lines, "\n")
  ))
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

build_vim_colorscheme(VIM_VARIANTS.dark)
build_vim_colorscheme(VIM_VARIANTS.light)
build_after_python()
build_ghostty_theme(palette, "extras/ghostty/blade-runner", "Blade Runner for Ghostty", "lua/blade-runner/palette.lua")
build_ghostty_theme(
  palette_light,
  "extras/ghostty/blade-runner-light",
  "Blade Runner Light for Ghostty",
  "lua/blade-runner/light/palette.lua"
)
build_bloom_shader()
build_light_bloom_shader()
build_readme_palette()
