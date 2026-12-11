#!/usr/bin/env lua
-- Generate Helix and TextMate/bat editor themes from lua/blade-runner/palette.lua.
-- Usage: nvim --headless -u NONE -l scripts/extras/editors.lua

local M = {}

local function repo_root()
  local src = debug.getinfo(1, "S").source
  if src:sub(1, 1) == "@" then
    src = src:sub(2)
  end
  local dir = src:match("^(.*)[/\\]scripts[/\\]extras[/\\]editors%.lua$")
  if dir and dir ~= "" then
    return dir
  end
  return "."
end

local function ensure_dir(path)
  if vim and vim.fn and vim.fn.mkdir then
    vim.fn.mkdir(path, "p")
  else
    os.execute(string.format('mkdir -p %q', path))
  end
end

local function write_file(path, content)
  local dir = path:match("^(.*)[/\\][^/\\]+$")
  if dir and dir ~= "" then
    ensure_dir(dir)
  end
  local f, err = io.open(path, "w")
  if not f then
    error("failed to write " .. path .. ": " .. tostring(err))
  end
  f:write(content)
  f:close()
end

-- Ordered palette sections mirroring lua/blade-runner/palette.lua 1:1
local PALETTE_SECTIONS = {
  {
    header = "# Surfaces & borders",
    keys = { "bg", "bg_dark", "bg_elevated", "bg_highlight", "border", "border_subtle", "indent" },
  },
  {
    header = "# Foregrounds",
    keys = { "fg", "fg_muted", "fg_dim", "fg_disabled", "gutter", "white" },
  },
  {
    header = "# Syntax neons",
    keys = { "teal", "pink", "coral", "red", "gold", "cream", "yellow", "blue", "ice" },
  },
  {
    header = "# Semantic accents",
    keys = { "cursor", "selection", "selection_solid", "accent", "link", "amber", "crimson" },
  },
  {
    header = "# Diagnostics",
    keys = { "error", "warning", "info", "hint" },
  },
  {
    header = "# Pre-composited opaque tints on bg",
    keys = {
      "diff_add_bg",
      "diff_del_bg",
      "diff_change_bg",
      "diff_word_add_bg",
      "diff_word_del_bg",
      "diag_error_bg",
      "diag_warn_bg",
      "diag_info_bg",
      "diag_hint_bg",
      "search_bg",
      "doc_read_bg",
      "doc_write_bg",
      "match_paren_bg",
      "inline_code_bg",
      "heading_bg",
      "regex_bg",
    },
  },
}

local function format_toml_style(spec)
  if type(spec) == "string" then
    return string.format('"%s"', spec)
  end
  local fields = {}
  if spec.fg then
    fields[#fields + 1] = string.format('fg = "%s"', spec.fg)
  end
  if spec.bg then
    fields[#fields + 1] = string.format('bg = "%s"', spec.bg)
  end
  if spec.underline then
    local u = {}
    if spec.underline.color then
      u[#u + 1] = string.format('color = "%s"', spec.underline.color)
    end
    if spec.underline.style then
      u[#u + 1] = string.format('style = "%s"', spec.underline.style)
    end
    fields[#fields + 1] = "underline = { " .. table.concat(u, ", ") .. " }"
  end
  if spec.modifiers and #spec.modifiers > 0 then
    local mods = {}
    for _, m in ipairs(spec.modifiers) do
      mods[#mods + 1] = string.format('"%s"', m)
    end
    fields[#fields + 1] = "modifiers = [" .. table.concat(mods, ", ") .. "]"
  end
  return "{ " .. table.concat(fields, ", ") .. " }"
end

function M.build_helix(palette)
  -- Validate rainbow order matches palette.rainbow 1:1
  local rainbow_names = { "blue", "gold", "yellow", "red", "teal", "cream" }
  assert(#rainbow_names == #palette.rainbow, "rainbow length mismatch with palette.lua")
  for i, name in ipairs(rainbow_names) do
    assert(palette[name] == palette.rainbow[i], "rainbow mismatch at index " .. i .. ": " .. name)
  end

  local sections = {
    {
      header = "# Syntax highlighting",
      entries = {
        { "attribute", { fg = "yellow", modifiers = { "italic" } } },

        { "type", "gold" },
        { "type.builtin", "coral" },
        { "type.parameter", "gold" },
        { "type.enum", "gold" },
        { "type.enum.variant", "gold" },
        { "constructor", "teal" },

        { "constant", "fg" },
        { "constant.builtin", "yellow" },
        { "constant.builtin.boolean", "yellow" },
        { "constant.character", "yellow" },
        { "constant.character.escape", "yellow" },
        { "constant.numeric", "red" },
        { "constant.numeric.integer", "red" },
        { "constant.numeric.float", "red" },

        { "string", "cream" },
        { "string.regexp", { fg = "yellow", bg = "regex_bg" } },
        { "string.special", "yellow" },
        { "string.special.path", "cream" },
        { "string.special.url", { fg = "accent", underline = { style = "line" } } },
        { "string.special.symbol", "yellow" },

        { "comment", { fg = "fg_dim", modifiers = { "italic" } } },
        { "comment.line", { fg = "fg_dim", modifiers = { "italic" } } },
        { "comment.line.documentation", { fg = "fg_dim", modifiers = { "italic" } } },
        { "comment.block", { fg = "fg_dim", modifiers = { "italic" } } },
        { "comment.block.documentation", { fg = "fg_dim", modifiers = { "italic" } } },
        { "comment.unused", { fg = "fg_disabled", modifiers = { "italic" } } },

        { "variable", "fg" },
        { "variable.builtin", { fg = "ice", modifiers = { "italic" } } },
        { "variable.parameter", "fg" },
        { "variable.other.member", "ice" },
        { "variable.other.member.private", "ice" },

        { "label", "gold" },

        { "punctuation", "blue" },
        { "punctuation.delimiter", "fg_muted" },
        { "punctuation.bracket", "blue" },
        { "punctuation.special", "blue" },

        { "keyword", "pink" },
        { "keyword.control", "pink" },
        { "keyword.control.conditional", "pink" },
        { "keyword.control.repeat", "pink" },
        { "keyword.control.import", "pink" },
        { "keyword.control.return", "pink" },
        { "keyword.control.exception", "pink" },
        { "keyword.operator", "pink" },
        { "keyword.directive", "yellow" },
        { "keyword.function", "pink" },
        { "keyword.storage", "pink" },
        { "keyword.storage.type", "pink" },
        { "keyword.storage.modifier", "blue" },

        { "operator", "blue" },

        { "function", "teal" },
        { "function.builtin", "yellow" },
        { "function.method", "teal" },
        { "function.macro", "teal" },
        { "function.special", "teal" },

        { "tag", "teal" },
        { "tag.builtin", "teal" },
        { "namespace", "gold" },
        { "special", "yellow" },
        { "embedded", "fg_muted" },
      },
    },
    {
      header = "# Markup",
      entries = {
        { "markup.heading", { fg = "teal", bg = "heading_bg", modifiers = { "bold" } } },
        { "markup.heading.marker", { fg = "teal", bg = "heading_bg", modifiers = { "bold" } } },
        { "markup.heading.1", { fg = "teal", bg = "heading_bg", modifiers = { "bold" } } },
        { "markup.heading.2", { fg = "teal", bg = "heading_bg", modifiers = { "bold" } } },
        { "markup.heading.3", { fg = "teal", bg = "heading_bg", modifiers = { "bold" } } },
        { "markup.heading.4", { fg = "teal", bg = "heading_bg", modifiers = { "bold" } } },
        { "markup.heading.5", { fg = "teal", bg = "heading_bg", modifiers = { "bold" } } },
        { "markup.heading.6", { fg = "teal", bg = "heading_bg", modifiers = { "bold" } } },
        { "markup.list", "teal" },
        { "markup.list.unnumbered", "teal" },
        { "markup.list.numbered", "teal" },
        { "markup.list.checked", "teal" },
        { "markup.list.unchecked", "fg_muted" },
        { "markup.bold", { fg = "coral", modifiers = { "bold" } } },
        { "markup.italic", { fg = "red", modifiers = { "italic" } } },
        { "markup.strikethrough", { fg = "fg_dim", modifiers = { "crossed_out" } } },
        { "markup.link", "blue" },
        { "markup.link.url", { fg = "accent", underline = { style = "line" } } },
        { "markup.link.label", "link" },
        { "markup.link.text", "link" },
        { "markup.quote", { fg = "fg_dim", modifiers = { "italic" } } },
        { "markup.raw", { fg = "yellow", bg = "inline_code_bg" } },
        { "markup.raw.inline", { fg = "yellow", bg = "inline_code_bg" } },
        { "markup.raw.block", "cream" },
        { "markup.normal.completion", "fg" },
        { "markup.normal.hover", "fg" },
        { "markup.heading.completion", { fg = "teal", modifiers = { "bold" } } },
        { "markup.heading.hover", { fg = "teal", modifiers = { "bold" } } },
        { "markup.raw.inline.completion", { fg = "yellow", bg = "inline_code_bg" } },
        { "markup.raw.inline.hover", { fg = "yellow", bg = "inline_code_bg" } },
      },
    },
    {
      header = "# Diff",
      entries = {
        { "diff.plus", { fg = "teal", bg = "diff_add_bg" } },
        { "diff.plus.gutter", "accent" },
        { "diff.minus", { fg = "red", bg = "diff_del_bg" } },
        { "diff.minus.gutter", "crimson" },
        { "diff.delta", { fg = "gold", bg = "diff_change_bg" } },
        { "diff.delta.moved", "blue" },
        { "diff.delta.conflict", "cursor" },
        { "diff.delta.gutter", "amber" },
      },
    },
    {
      header = "# Editor interface",
      entries = {
        { "ui.background", { bg = "bg" } },
        { "ui.background.separator", "border" },

        { "ui.cursor", { fg = "bg", bg = "fg_muted" } },
        { "ui.cursor.normal", { fg = "bg", bg = "accent" } },
        { "ui.cursor.insert", { fg = "bg", bg = "blue" } },
        { "ui.cursor.select", { fg = "bg", bg = "amber" } },
        { "ui.cursor.match", { fg = "yellow", bg = "match_paren_bg", modifiers = { "bold" } } },
        { "ui.cursor.primary", { fg = "bg", bg = "cursor" } },
        { "ui.cursor.primary.normal", { fg = "bg", bg = "cursor" } },
        { "ui.cursor.primary.insert", { fg = "bg", bg = "blue" } },
        { "ui.cursor.primary.select", { fg = "bg", bg = "amber" } },

        { "ui.debug.breakpoint", "cursor" },
        { "ui.debug.active", "amber" },

        { "ui.gutter", { bg = "bg" } },
        { "ui.gutter.selected", { bg = "bg_highlight" } },
        { "ui.linenr", "gutter" },
        { "ui.linenr.selected", { fg = "amber", bg = "bg_highlight", modifiers = { "bold" } } },

        { "ui.statusline", { fg = "fg", bg = "bg_dark" } },
        { "ui.statusline.inactive", { fg = "fg_dim", bg = "bg_dark" } },
        { "ui.statusline.normal", { fg = "bg_dark", bg = "accent", modifiers = { "bold" } } },
        { "ui.statusline.insert", { fg = "bg_dark", bg = "blue", modifiers = { "bold" } } },
        { "ui.statusline.select", { fg = "bg_dark", bg = "amber", modifiers = { "bold" } } },
        { "ui.statusline.separator", "border" },

        { "ui.bufferline", { fg = "fg_muted", bg = "bg_dark" } },
        { "ui.bufferline.active", { fg = "fg", bg = "bg", modifiers = { "bold" } } },
        { "ui.bufferline.background", { bg = "bg_dark" } },

        { "ui.popup", { fg = "fg", bg = "bg_dark" } },
        { "ui.popup.info", { fg = "fg", bg = "bg_dark" } },
        { "ui.picker.header", { fg = "fg_muted", bg = "bg_elevated" } },
        { "ui.picker.header.column", { fg = "fg_muted", bg = "bg_elevated" } },
        { "ui.picker.header.column.active", { fg = "teal", bg = "bg_elevated", modifiers = { "bold" } } },
        { "ui.window", "border_subtle" },
        { "ui.help", { fg = "fg", bg = "bg_dark" } },

        { "ui.text", "fg" },
        { "ui.text.focus", { fg = "white", bg = "selection_solid", modifiers = { "bold" } } },
        { "ui.text.inactive", "fg_dim" },
        { "ui.text.info", "teal" },
        { "ui.text.directory", "teal" },
        { "ui.text.symlink", "accent" },

        { "ui.virtual.ruler", { bg = "bg_highlight" } },
        { "ui.virtual.whitespace", "indent" },
        { "ui.virtual.indent-guide", "indent" },
        { "ui.virtual.inlay-hint", { fg = "fg_dim", bg = "bg_elevated", modifiers = { "italic" } } },
        { "ui.virtual.inlay-hint.parameter", { fg = "fg_dim", bg = "bg_elevated", modifiers = { "italic" } } },
        { "ui.virtual.inlay-hint.type", { fg = "fg_dim", bg = "bg_elevated", modifiers = { "italic" } } },
        { "ui.virtual.wrap", "indent" },
        { "ui.virtual.jump-label", { fg = "cursor", modifiers = { "bold" } } },

        { "ui.menu", { fg = "fg", bg = "bg_dark" } },
        { "ui.menu.selected", { fg = "white", bg = "selection_solid" } },
        { "ui.menu.scroll", { fg = "border", bg = "bg_dark" } },

        { "ui.selection", { bg = "selection" } },
        { "ui.selection.primary", { bg = "selection" } },
        { "ui.highlight", { bg = "bg_highlight" } },
        { "ui.highlight.frameline", { bg = "diff_change_bg" } },

        { "ui.cursorline.primary", { bg = "bg_highlight" } },
        { "ui.cursorline.secondary", { bg = "bg_elevated" } },
        { "ui.cursorcolumn.primary", { bg = "bg_highlight" } },
        { "ui.cursorcolumn.secondary", { bg = "bg_elevated" } },
      },
    },
    {
      header = "# Diagnostics & snippets",
      entries = {
        { "warning", "warning" },
        { "warning.diagnostic.inline", { fg = "warning", bg = "diag_warn_bg" } },
        { "error", "error" },
        { "error.diagnostic.inline", { fg = "error", bg = "diag_error_bg" } },
        { "info", "info" },
        { "info.diagnostic.inline", { fg = "info", bg = "diag_info_bg" } },
        { "hint", "hint" },
        { "hint.diagnostic.inline", { fg = "hint", bg = "diag_hint_bg" } },

        { "diagnostic", { underline = { style = "curl" } } },
        { "diagnostic.hint", { underline = { color = "hint", style = "curl" } } },
        { "diagnostic.info", { underline = { color = "info", style = "curl" } } },
        { "diagnostic.warning", { underline = { color = "warning", style = "curl" } } },
        { "diagnostic.error", { underline = { color = "error", style = "curl" } } },
        { "diagnostic.unnecessary", { modifiers = { "dim" } } },
        { "diagnostic.deprecated", { modifiers = { "crossed_out" } } },

        { "tabstop", { bg = "match_paren_bg" } },
      },
    },
  }

  local lines = {
    "# Blade Runner theme for Helix",
    "# Generated from lua/blade-runner/palette.lua — do not edit by hand.",
    "# Regenerate with: nvim --headless -u NONE -l scripts/extras/editors.lua",
    "",
  }

  for _, sec in ipairs(sections) do
    lines[#lines + 1] = sec.header
    for _, item in ipairs(sec.entries) do
      lines[#lines + 1] = string.format('"%s" = %s', item[1], format_toml_style(item[2]))
    end
    lines[#lines + 1] = ""
  end

  -- Rainbow bracket cycle (matches Zed accents & palette.rainbow 1:1)
  local quoted_rainbow = {}
  for _, name in ipairs(rainbow_names) do
    quoted_rainbow[#quoted_rainbow + 1] = string.format('"%s"', name)
  end
  lines[#lines + 1] = "# Rainbow brackets"
  lines[#lines + 1] = "rainbow = [" .. table.concat(quoted_rainbow, ", ") .. "]"
  lines[#lines + 1] = ""

  -- Palette table (must be last in TOML so all keys above belong to the root table)
  lines[#lines + 1] = "[palette]"
  for idx, sec in ipairs(PALETTE_SECTIONS) do
    if idx > 1 then
      lines[#lines + 1] = ""
    end
    lines[#lines + 1] = sec.header
    for _, key in ipairs(sec.keys) do
      local hex = assert(palette[key], "missing palette key: " .. key)
      lines[#lines + 1] = string.format('%s = "%s"', key, hex)
    end
  end

  return table.concat(lines, "\n") .. "\n"
end

local function xml_escape(str)
  return (str:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub('"', "&quot;"))
end

local function plist_kv(indent, key, val)
  return string.format(
    "%s<key>%s</key>\n%s<string>%s</string>",
    indent,
    xml_escape(key),
    indent,
    xml_escape(val)
  )
end

function M.build_tmtheme(c)
  local global_settings = {
    { "background", c.bg },
    { "foreground", c.fg },
    { "caret", c.cursor },
    { "invisibles", c.indent },
    { "lineHighlight", c.bg_highlight },
    { "selection", c.selection },
    { "selectionBorder", c.selection_solid },
    { "inactiveSelection", c.bg_elevated },
    { "gutter", c.bg },
    { "gutterForeground", c.gutter },
    { "guide", c.indent },
    { "activeGuide", c.accent },
    { "stackGuide", c.border },
    { "findHighlight", c.amber },
    { "findHighlightForeground", c.bg_dark },
    { "highlight", c.search_bg },
    { "highlightForeground", c.fg },
    { "bracketsForeground", c.yellow },
    { "bracketsOptions", "underline" },
    { "bracketContentsForeground", c.yellow },
    { "bracketContentsOptions", "underline" },
    { "tagsForeground", c.teal },
    { "tagsOptions", "stippled_underline" },
    { "accent", c.accent },
    { "misspelling", c.error },
    { "foldMarker", c.amber },
    { "shadow", c.bg_dark },
    { "minimapBorder", c.border_subtle },
  }

  local rules = {
    {
      name = "Comments",
      scope = "comment, punctuation.definition.comment",
      settings = { foreground = c.fg_dim, fontStyle = "italic" },
    },
    {
      name = "Strings",
      scope = "string, string.quoted, string.template, string.unquoted, punctuation.definition.string",
      settings = { foreground = c.cream },
    },
    {
      name = "Regular Expressions",
      scope = "string.regexp, constant.other.character-class.regexp",
      settings = { foreground = c.yellow, background = c.regex_bg },
    },
    {
      name = "String Escapes & Placeholders",
      scope = "constant.character.escape, constant.other.placeholder, string.other.symbol",
      settings = { foreground = c.yellow },
    },
    {
      name = "String Interpolation Punctuation",
      scope = "punctuation.section.embedded, punctuation.definition.template-expression, punctuation.section.interpolation",
      settings = { foreground = c.blue },
    },
    {
      name = "Booleans, Constants & Characters",
      scope = "constant, constant.language, constant.character, constant.other.symbol, support.constant",
      settings = { foreground = c.yellow },
    },
    {
      name = "Numbers",
      scope = "constant.numeric",
      settings = { foreground = c.red },
    },
    {
      name = "Keywords, Control Flow, Storage & Imports",
      scope = "keyword, keyword.control, keyword.other, storage, storage.type",
      settings = { foreground = c.pink },
    },
    {
      name = "Storage Modifiers & Exports",
      scope = "storage.modifier, keyword.control.export",
      settings = { foreground = c.blue },
    },
    {
      name = "Preprocessor Directives",
      scope = "meta.preprocessor, entity.name.function.preprocessor, keyword.control.directive",
      settings = { foreground = c.yellow },
    },
    {
      name = "Special Language Variables (self, this, super)",
      scope = "variable.language, variable.language.this, variable.language.self, variable.language.super",
      settings = { foreground = c.ice, fontStyle = "italic" },
    },
    {
      name = "Operators",
      scope = "keyword.operator, punctuation.accessor",
      settings = { foreground = c.blue },
    },
    {
      name = "Word Operators",
      scope = "keyword.operator.word, keyword.operator.new, keyword.operator.expression, keyword.operator.typeof, keyword.operator.instanceof, keyword.operator.in, keyword.operator.of, keyword.operator.logical.python, keyword.operator.sizeof, keyword.operator.delete",
      settings = { foreground = c.pink },
    },
    {
      name = "Punctuation & Brackets",
      scope = "punctuation, punctuation.bracket, punctuation.section, meta.brace",
      settings = { foreground = c.blue },
    },
    {
      name = "Punctuation Delimiters",
      scope = "punctuation.separator, punctuation.terminator",
      settings = { foreground = c.fg_muted },
    },
    {
      name = "Functions, Methods, Macros & Constructors",
      scope = "entity.name.function, meta.function-call entity.name.function, variable.function, support.function.macro, entity.name.function.macro, entity.name.function.constructor",
      settings = { foreground = c.teal },
    },
    {
      name = "Built-in Functions",
      scope = "support.function",
      settings = { foreground = c.yellow },
    },
    {
      name = "Types, Classes, Interfaces, Modules & Labels",
      scope = "entity.name.type, entity.name.class, entity.name.struct, entity.name.enum, entity.name.interface, entity.name.trait, entity.name.union, entity.other.inherited-class, entity.name.namespace, entity.name.module, entity.name.package, entity.name.label, support.class, meta.type.name, storage.type.user-defined",
      settings = { foreground = c.gold },
    },
    {
      name = "Built-in Types",
      scope = "support.type, support.type.primitive, support.type.builtin, storage.type.primitive, storage.type.built-in, storage.type.numeric, storage.type.boolean, storage.type.string, entity.name.type.primitive, entity.name.type.numeric, keyword.type",
      settings = { foreground = c.coral },
    },
    {
      name = "Properties, Fields & Attributes",
      scope = "variable.other.property, variable.other.member, variable.other.object.property, meta.property-name, support.type.property-name, entity.other.attribute-name",
      settings = { foreground = c.ice },
    },
    {
      name = "Attributes, Decorators & Annotations",
      scope = "entity.other.attribute-name.decorator, meta.annotation, meta.decorator, storage.type.annotation, punctuation.definition.annotation, punctuation.definition.decorator, meta.attribute",
      settings = { foreground = c.yellow, fontStyle = "italic" },
    },
    {
      name = "Tags & CSS ID Selectors",
      scope = "entity.name.tag, entity.other.attribute-name.id.css",
      settings = { foreground = c.teal },
    },
    {
      name = "Tag Delimiters",
      scope = "punctuation.definition.tag",
      settings = { foreground = c.fg_muted },
    },
    {
      name = "CSS Class Selectors",
      scope = "entity.other.attribute-name.class.css",
      settings = { foreground = c.gold },
    },
    {
      name = "CSS Pseudo Selectors",
      scope = "entity.other.attribute-name.pseudo-class.css, entity.other.attribute-name.pseudo-element.css",
      settings = { foreground = c.yellow, fontStyle = "italic" },
    },
    {
      name = "JSON, YAML & TOML Keys",
      scope = "support.type.property-name.json, entity.name.tag.yaml, support.type.property-name.toml, keyword.key.toml",
      settings = { foreground = c.teal },
    },
    {
      name = "TOML Table Headers",
      scope = "entity.name.section.table.toml, entity.other.attribute-name.table.toml",
      settings = { foreground = c.gold },
    },
    {
      name = "Variables & Parameters",
      scope = "variable, variable.other, variable.parameter",
      settings = { foreground = c.fg },
    },
    {
      name = "Special Language Variables",
      scope = "variable.language",
      settings = { foreground = c.red, fontStyle = "italic" },
    },
    {
      name = "Markdown Headings",
      scope = "markup.heading, entity.name.section, punctuation.definition.heading",
      settings = { foreground = c.teal, background = c.heading_bg, fontStyle = "bold" },
    },
    {
      name = "Markdown Bold",
      scope = "markup.bold, punctuation.definition.bold",
      settings = { foreground = c.coral, fontStyle = "bold" },
    },
    {
      name = "Markdown Italic",
      scope = "markup.italic, punctuation.definition.italic",
      settings = { foreground = c.red, fontStyle = "italic" },
    },
    {
      name = "Markdown Bold Italic",
      scope = "markup.bold markup.italic, markup.italic markup.bold",
      settings = { foreground = c.coral, fontStyle = "bold italic" },
    },
    {
      name = "Markdown Strikethrough",
      scope = "markup.strikethrough",
      settings = { foreground = c.fg_dim },
    },
    {
      name = "Markdown Inline Code",
      scope = "markup.raw.inline, markup.inline.raw",
      settings = { foreground = c.yellow, background = c.inline_code_bg },
    },
    {
      name = "Markdown Code Block",
      scope = "markup.raw.block, markup.fenced_code.block",
      settings = { foreground = c.cream },
    },
    {
      name = "Markdown Link Text",
      scope = "string.other.link.title, string.other.link.description, markup.underline.link.image, meta.link.inline.description",
      settings = { foreground = c.link },
    },
    {
      name = "Markdown Link URI",
      scope = "markup.underline.link, meta.link.inline string.other.link, string.other.link.destination",
      settings = { foreground = c.accent, fontStyle = "underline" },
    },
    {
      name = "Markdown Blockquote",
      scope = "markup.quote",
      settings = { foreground = c.fg_dim, fontStyle = "italic" },
    },
    {
      name = "Markdown List Markers",
      scope = "markup.list punctuation.definition.list_item, beginning.punctuation.definition.list",
      settings = { foreground = c.teal },
    },
    {
      name = "Markdown Horizontal Rule",
      scope = "meta.separator.markdown",
      settings = { foreground = c.border },
    },
    {
      name = "Diff Inserted",
      scope = "markup.inserted, meta.diff.header.to-file",
      settings = { foreground = c.teal, background = c.diff_add_bg },
    },
    {
      name = "Diff Deleted",
      scope = "markup.deleted, meta.diff.header.from-file",
      settings = { foreground = c.red, background = c.diff_del_bg },
    },
    {
      name = "Diff Changed",
      scope = "markup.changed",
      settings = { foreground = c.gold, background = c.diff_change_bg },
    },
    {
      name = "Diff Header",
      scope = "meta.diff.header, meta.diff.index",
      settings = { foreground = c.blue },
    },
    {
      name = "Diff Range",
      scope = "meta.diff.range",
      settings = { foreground = c.fg_muted },
    },
    {
      name = "Invalid",
      scope = "invalid, invalid.illegal",
      settings = { foreground = c.error, background = c.diag_error_bg },
    },
    {
      name = "Deprecated",
      scope = "invalid.deprecated",
      settings = { foreground = c.warning, background = c.diag_warn_bg, fontStyle = "italic" },
    },
  }

  local lines = {
    '<?xml version="1.0" encoding="UTF-8"?>',
    '<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">',
    '<!-- Generated from lua/blade-runner/palette.lua via scripts/extras/editors.lua (do not edit by hand). -->',
    '<plist version="1.0">',
    '<dict>',
    plist_kv("  ", "name", "Blade Runner"),
    plist_kv("  ", "semanticClass", "theme.dark.blade-runner"),
    plist_kv("  ", "colorSpaceName", "sRGB"),
    plist_kv("  ", "uuid", "8B4E7A20-2019-4F0A-9C3E-72E7CCFF83A8"),
    '  <key>settings</key>',
    '  <array>',
    '    <dict>',
    '      <key>settings</key>',
    '      <dict>',
  }

  for _, item in ipairs(global_settings) do
    lines[#lines + 1] = plist_kv("        ", item[1], item[2])
  end

  lines[#lines + 1] = '      </dict>'
  lines[#lines + 1] = '    </dict>'

  local setting_order = { "foreground", "background", "fontStyle" }
  for _, rule in ipairs(rules) do
    lines[#lines + 1] = '    <dict>'
    lines[#lines + 1] = plist_kv("      ", "name", rule.name)
    lines[#lines + 1] = plist_kv("      ", "scope", rule.scope)
    lines[#lines + 1] = '      <key>settings</key>'
    lines[#lines + 1] = '      <dict>'
    for _, k in ipairs(setting_order) do
      if rule.settings[k] then
        lines[#lines + 1] = plist_kv("        ", k, rule.settings[k])
      end
    end
    lines[#lines + 1] = '      </dict>'
    lines[#lines + 1] = '    </dict>'
  end

  lines[#lines + 1] = '  </array>'
  lines[#lines + 1] = '</dict>'
  lines[#lines + 1] = '</plist>'

  return table.concat(lines, "\n") .. "\n"
end

function M.build(palette, root)
  root = root or repo_root()
  if not palette then
    package.path = root .. "/lua/?.lua;" .. root .. "/lua/?/init.lua;" .. package.path
    palette = require("blade-runner.palette")
  end
  write_file(root .. "/extras/helix/blade-runner.toml", M.build_helix(palette))
  write_file(root .. "/extras/bat/Blade Runner.tmTheme", M.build_tmtheme(palette))
end

if debug.getinfo(3) == nil then
  M.build()
end

return M
