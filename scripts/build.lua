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

local function vec3_lin(hex)
  local r, g, b = hex_to_rgb(hex)
  return string.format("vec3(%.5f, %.5f, %.5f)", r ^ 2.2, g ^ 2.2, b ^ 2.2)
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
  write_file("extras/ghostty/blade-runner", table.concat(lines, "\n"))
end

-- 4. extras/ghostty/blade-runner-bloom.glsl (constants block)
local function build_bloom_shader()
  local surfaces_primary = {
    { "BG0", palette.bg, "editor background" },
    { "BG1", palette.bg_highlight, "cursorline / active line" },
    { "BG_DARK", palette.bg_dark, "statusline / dark panel" },
  }
  local surfaces_tinted = {
    { "BG2", palette.inline_code_bg, "inline code / subtle cyan tint" },
    { "BG_HEADING", palette.heading_bg, "markdown heading / info tint" },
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
    { "BG_REGEX", palette.regex_bg, "regexp span tint" },
  }
  local glowing_tokens = {
    { "C_TEAL", palette.teal, "functions / methods / headings (Widest 490)" },
    { "C_GRN", palette.ansi[2], "ANSI green (Widest 490)" },
    { "C_CYN", palette.ansi[6], "ANSI cyan (Widest 490)" },
    { "C_PINK", palette.pink, "keywords (Strong 475)" },
    { "C_BRTMAG", palette.ansi[13], "ANSI bright magenta (Strong 475)" },
    { "C_CORAL", palette.coral, "built-in types / bold (Strong 475)" },
    { "C_RED", palette.red, "numbers / italic / crimson (Strong 475)" },
    { "C_ANSIRED", palette.ansi[1], "ANSI red (Strong 475)" },
    { "C_BRTRED", palette.ansi[9], "ANSI bright red (Strong 475)" },
    { "C_CURSOR", palette.cursor, "cursor / ANSI magenta (Strong 475)" },
    { "C_ERR", palette.error, "diagnostic error (Strong 475)" },
    { "C_WARN", palette.warning, "diagnostic warning (Strong 475)" },
    { "C_YELLOW", palette.yellow, "builtins / booleans / attributes / escapes (Strong 475)" },
    { "C_GOLD", palette.gold, "types / interfaces (Balanced 470)" },
    { "C_AMBER", palette.amber, "ANSI yellow / active line nr (Balanced 470)" },
    { "C_BLUE", palette.blue, "operators / brackets (Shimmer 460)" },
  }

  local lines = {
    "// Primary Blade Runner canvas surfaces (used for strict theme-locking)",
  }
  for _, item in ipairs(surfaces_primary) do
    lines[#lines + 1] = string.format("const vec3 %-9s = %s; // %s %s", item[1], vec3_srgb(item[2]), item[2], item[3])
  end
  lines[#lines + 1] = string.format("const vec3 %-13s = %s;", "BG0_LIN", vec3_lin(palette.bg))
  lines[#lines + 1] = string.format("const vec3 %-13s = %s;", "BG1_LIN", vec3_lin(palette.bg_highlight))
  lines[#lines + 1] = ""
  lines[#lines + 1] = "// Additional Blade Runner tinted surfaces (excluded from glyph classification)"
  for _, item in ipairs(surfaces_tinted) do
    lines[#lines + 1] = string.format("const vec3 %-11s = %s; // %s %s", item[1], vec3_srgb(item[2]), item[2], item[3])
  end
  lines[#lines + 1] = ""
  lines[#lines + 1] = "// Glowing Blade Runner palette tokens & precomputed linear-RGB (gamma 2.2) equivalents"
  for _, item in ipairs(glowing_tokens) do
    lines[#lines + 1] = string.format("const vec3 %-9s = %s; // %s %s", item[1], vec3_srgb(item[2]), item[2], item[3])
  end
  lines[#lines + 1] = ""
  for _, item in ipairs(glowing_tokens) do
    lines[#lines + 1] = string.format("const vec3 %-13s = %s;", item[1] .. "_LIN", vec3_lin(item[2]))
  end

  local src = read_file("extras/ghostty/blade-runner-bloom.glsl")
  local updated = replace_block(
    src,
    "// BEGIN GENERATED PALETTE — do not edit by hand; run scripts/build.lua",
    "// END GENERATED PALETTE",
    table.concat(lines, "\n")
  )
  write_file("extras/ghostty/blade-runner-bloom.glsl", updated)
end

-- 5. README.md (Syntax Palette table)
local function build_readme_palette()
  local rows = {
    { "Background", "background.png", "Background " .. palette.bg, "background.png", "Background " .. palette.bg, palette.bg },
    { "Function / Method", "function.png", "render() standard", "function-glow.png", "render() glow", palette.teal },
    { "Keyword", "keyword.png", "return standard", "keyword-glow.png", "return glow", palette.pink },
    { "Built-in Type", "builtin.png", "string standard", "builtin-glow.png", "string glow", palette.coral },
    { "Number", "number.png", "2019 standard", "number-glow.png", "2019 glow", palette.red },
    { "Type / Interface", "type.png", "Replicant standard", "type-glow.png", "Replicant glow", palette.gold },
    { "String", "string.png", "SELECT id standard", "string-glow.png", "SELECT id glow", palette.cream },
    { "Attribute / Constant", "attribute.png", "@inline standard", "attribute-glow.png", "@inline glow", palette.yellow },
    { "Operator / Bracket", "operator.png", ":= { } standard", "operator-glow.png", ":= { } glow", palette.blue },
    { "Property / Field", "property.png", ".nexus", "property.png", ".nexus", palette.ice },
    { "Foreground / Var", "foreground.png", "deckard", "foreground.png", "deckard", palette.fg },
    { "Comment", "comment.png", "// replicant", "comment.png", "// replicant", palette.fg_dim },
    { "Link Text", "link-text.png", "[docs]", "link-text.png", "[docs]", palette.link },
    { "Link URI", "link-uri.png", "zed.dev", "link-uri.png", "zed.dev", palette.accent },
  }

  local lines = {
    "| Scope | Standard | Ghostty Bloom | HEX |",
    "| --- | :---: | :---: | --- |",
  }
  for _, r in ipairs(rows) do
    lines[#lines + 1] = string.format(
      '| %s | <img src="assets/palette/%s" alt="%s" width="156" height="34"> | <img src="assets/palette/%s" alt="%s" width="156" height="34"> | `%s` |',
      r[1], r[2], r[3], r[4], r[5], r[6]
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

build_vim_colorscheme()
build_after_python()
build_ghostty_theme()
build_bloom_shader()
build_readme_palette()
