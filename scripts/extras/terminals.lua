#!/usr/bin/env lua
-- Generate pure-palette terminal color schemes from lua/blade-runner/palette.lua.
-- Usage: nvim --headless -u NONE -l scripts/extras/terminals.lua

local function repo_root()
  local src = debug.getinfo(1, "S").source
  if src:sub(1, 1) == "@" then
    src = src:sub(2)
  end
  local dir = src:match("^(.*)[/\\]scripts[/\\]extras[/\\]terminals%.lua$")
  if dir and dir ~= "" then
    return dir
  end
  return "."
end

local ROOT = repo_root()
local HEADER = "Generated from lua/blade-runner/palette.lua by scripts/extras/terminals.lua — do not edit by hand."

local function ensure_dir(dir)
  if vim and vim.fn then
    vim.fn.mkdir(dir, "p")
  else
    local ok = os.execute('mkdir -p "' .. dir .. '"')
    if not ok then
      error("failed to create directory: " .. dir)
    end
  end
end

local function write_file(root, rel, content)
  local path = root .. "/" .. rel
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

local function strip_hash(hex)
  local raw = hex:match("^#(%x%x%x%x%x%x)$")
  if not raw then
    error("invalid hex color: " .. tostring(hex))
  end
  return raw
end

local ANSI_NAMES = {
  "black",
  "red",
  "green",
  "yellow",
  "blue",
  "magenta",
  "cyan",
  "white",
}

-- 1. Kitty (extras/kitty/blade-runner.conf)
local function build_kitty(p, root)
  local lines = {
    "# vim:ft=kitty",
    "# Blade Runner for Kitty",
    "# " .. HEADER,
    "",
    "# Basic colors",
    "foreground " .. p.fg,
    "background " .. p.bg,
    "selection_foreground " .. p.fg,
    "selection_background " .. p.selection_solid,
    "",
    "# Cursor colors",
    "cursor " .. p.cursor,
    "cursor_text_color " .. p.bg,
    "",
    "# URL highlight",
    "url_color " .. p.accent,
    "",
    "# Window borders",
    "active_border_color " .. p.teal,
    "inactive_border_color " .. p.border,
    "bell_border_color " .. p.amber,
    "",
    "# Tab bar",
    "tab_bar_background " .. p.bg_dark,
    "tab_bar_margin_color " .. p.bg_dark,
    "active_tab_foreground " .. p.bg,
    "active_tab_background " .. p.teal,
    "inactive_tab_foreground " .. p.fg_muted,
    "inactive_tab_background " .. p.bg_elevated,
    "",
    "# Marks",
    "mark1_foreground " .. p.bg,
    "mark1_background " .. p.teal,
    "mark2_foreground " .. p.bg,
    "mark2_background " .. p.amber,
    "mark3_foreground " .. p.bg,
    "mark3_background " .. p.pink,
    "",
    "# Normal ANSI colors (0-7)",
  }
  for i = 0, 7 do
    lines[#lines + 1] = string.format("color%d %s", i, p.ansi[i])
  end
  lines[#lines + 1] = ""
  lines[#lines + 1] = "# Bright ANSI colors (8-15)"
  for i = 8, 15 do
    lines[#lines + 1] = string.format("color%d %s", i, p.ansi[i])
  end
  lines[#lines + 1] = ""
  write_file(root, "extras/kitty/blade-runner.conf", table.concat(lines, "\n"))
end

-- 2. WezTerm (extras/wezterm/blade-runner.toml)
local function build_wezterm(p, root)
  local lines = {
    "# Blade Runner for WezTerm",
    "# " .. HEADER,
    "",
    "[colors]",
    string.format('foreground = "%s"', p.fg),
    string.format('background = "%s"', p.bg),
    string.format('cursor_bg = "%s"', p.cursor),
    string.format('cursor_fg = "%s"', p.bg),
    string.format('cursor_border = "%s"', p.cursor),
    string.format('selection_fg = "%s"', p.fg),
    string.format('selection_bg = "%s"', p.selection_solid),
    string.format('scrollbar_thumb = "%s"', p.border),
    string.format('split = "%s"', p.border_subtle),
    string.format('compose_cursor = "%s"', p.amber),
    "",
    "ansi = [",
  }
  for i = 0, 7 do
    lines[#lines + 1] = string.format('  "%s",', p.ansi[i])
  end
  lines[#lines + 1] = "]"
  lines[#lines + 1] = ""
  lines[#lines + 1] = "brights = ["
  for i = 8, 15 do
    lines[#lines + 1] = string.format('  "%s",', p.ansi[i])
  end
  lines[#lines + 1] = "]"

  local tab_lines = {
    "",
    "[colors.tab_bar]",
    string.format('background = "%s"', p.bg_dark),
    string.format('inactive_tab_edge = "%s"', p.border_subtle),
    "",
    "[colors.tab_bar.active_tab]",
    string.format('bg_color = "%s"', p.bg),
    string.format('fg_color = "%s"', p.teal),
    'intensity = "Bold"',
    'underline = "None"',
    "italic = false",
    "strikethrough = false",
    "",
    "[colors.tab_bar.inactive_tab]",
    string.format('bg_color = "%s"', p.bg_dark),
    string.format('fg_color = "%s"', p.fg_muted),
    "",
    "[colors.tab_bar.inactive_tab_hover]",
    string.format('bg_color = "%s"', p.bg_elevated),
    string.format('fg_color = "%s"', p.fg),
    "",
    "[colors.tab_bar.new_tab]",
    string.format('bg_color = "%s"', p.bg_dark),
    string.format('fg_color = "%s"', p.fg_muted),
    "",
    "[colors.tab_bar.new_tab_hover]",
    string.format('bg_color = "%s"', p.bg_elevated),
    string.format('fg_color = "%s"', p.teal),
    "",
    "[metadata]",
    'name = "Blade Runner"',
    'author = "alibi85"',
    'origin_url = "https://github.com/alibi85/blade-runner.nvim"',
    "",
  }
  for _, l in ipairs(tab_lines) do
    lines[#lines + 1] = l
  end
  write_file(root, "extras/wezterm/blade-runner.toml", table.concat(lines, "\n"))
end

-- 3. Alacritty >= 0.13 (extras/alacritty/blade-runner.toml)
local function build_alacritty(p, root)
  local lines = {
    "# Blade Runner for Alacritty (>= 0.13)",
    "# " .. HEADER,
    "",
    "[colors.primary]",
    string.format('background = "%s"', p.bg),
    string.format('foreground = "%s"', p.fg),
    string.format('dim_foreground = "%s"', p.fg_muted),
    string.format('bright_foreground = "%s"', p.white),
    "",
    "[colors.cursor]",
    string.format('text = "%s"', p.bg),
    string.format('cursor = "%s"', p.cursor),
    "",
    "[colors.vi_mode_cursor]",
    string.format('text = "%s"', p.bg),
    string.format('cursor = "%s"', p.teal),
    "",
    "[colors.selection]",
    string.format('text = "%s"', p.fg),
    string.format('background = "%s"', p.selection_solid),
    "",
    "[colors.search.matches]",
    string.format('foreground = "%s"', p.fg),
    string.format('background = "%s"', p.search_bg),
    "",
    "[colors.search.focused_match]",
    string.format('foreground = "%s"', p.fg),
    string.format('background = "%s"', p.search_active_bg),
    "",
    "[colors.hints.start]",
    string.format('foreground = "%s"', p.bg),
    string.format('background = "%s"', p.amber),
    "",
    "[colors.hints.end]",
    string.format('foreground = "%s"', p.bg),
    string.format('background = "%s"', p.teal),
    "",
    "[colors.footer_bar]",
    string.format('foreground = "%s"', p.fg),
    string.format('background = "%s"', p.bg_dark),
    "",
    "[colors.normal]",
  }
  for i, name in ipairs(ANSI_NAMES) do
    lines[#lines + 1] = string.format('%s = "%s"', name, p.ansi[i - 1])
  end
  lines[#lines + 1] = ""
  lines[#lines + 1] = "[colors.bright]"
  for i, name in ipairs(ANSI_NAMES) do
    lines[#lines + 1] = string.format('%s = "%s"', name, p.ansi[i + 7])
  end
  lines[#lines + 1] = ""
  write_file(root, "extras/alacritty/blade-runner.toml", table.concat(lines, "\n"))
end

-- 4. Warp (extras/warp/blade_runner.yaml)
local function build_warp(p, root)
  local lines = {
    "# Blade Runner for Warp",
    "# " .. HEADER,
    "",
    "name: Blade Runner",
    string.format("accent: '%s'", p.accent),
    string.format("cursor: '%s'", p.cursor),
    string.format("background: '%s'", p.bg),
    string.format("foreground: '%s'", p.fg),
    "details: darker",
    "terminal_colors:",
    "  normal:",
  }
  for i, name in ipairs(ANSI_NAMES) do
    lines[#lines + 1] = string.format("    %s: '%s'", name, p.ansi[i - 1])
  end
  lines[#lines + 1] = "  bright:"
  for i, name in ipairs(ANSI_NAMES) do
    lines[#lines + 1] = string.format("    %s: '%s'", name, p.ansi[i + 7])
  end
  lines[#lines + 1] = ""
  write_file(root, "extras/warp/blade_runner.yaml", table.concat(lines, "\n"))
end

-- 5. Windows Terminal (extras/windows-terminal/blade-runner.json)
-- Strict JSON without comments or extra keys (SchemeList schema sets additionalProperties: false).
local function build_windows_terminal(p, root)
  local entries = {
    { "name", "Blade Runner" },
    { "background", p.bg },
    { "foreground", p.fg },
    { "cursorColor", p.cursor },
    { "selectionBackground", p.selection_solid },
    { "black", p.ansi[0] },
    { "red", p.ansi[1] },
    { "green", p.ansi[2] },
    { "yellow", p.ansi[3] },
    { "blue", p.ansi[4] },
    { "purple", p.ansi[5] },
    { "cyan", p.ansi[6] },
    { "white", p.ansi[7] },
    { "brightBlack", p.ansi[8] },
    { "brightRed", p.ansi[9] },
    { "brightGreen", p.ansi[10] },
    { "brightYellow", p.ansi[11] },
    { "brightBlue", p.ansi[12] },
    { "brightPurple", p.ansi[13] },
    { "brightCyan", p.ansi[14] },
    { "brightWhite", p.ansi[15] },
  }
  local lines = { "{" }
  for i, pair in ipairs(entries) do
    local comma = (i < #entries) and "," or ""
    lines[#lines + 1] = string.format('  "%s": "%s"%s', pair[1], pair[2], comma)
  end
  lines[#lines + 1] = "}"
  lines[#lines + 1] = ""
  write_file(root, "extras/windows-terminal/blade-runner.json", table.concat(lines, "\n"))
end

-- 6. Foot (extras/foot/blade-runner.ini)
local function build_foot(p, root)
  local lines = {
    "# -*- conf -*-",
    "# Blade Runner for Foot",
    "# " .. HEADER,
    "",
    "[colors-dark]",
    "foreground=" .. strip_hash(p.fg),
    "background=" .. strip_hash(p.bg),
    "cursor=" .. strip_hash(p.bg) .. " " .. strip_hash(p.cursor),
    "",
    "# Normal ANSI colors (0-7)",
  }
  for i = 0, 7 do
    lines[#lines + 1] = string.format("regular%d=%s", i, strip_hash(p.ansi[i]))
  end
  lines[#lines + 1] = ""
  lines[#lines + 1] = "# Bright ANSI colors (8-15)"
  for i = 0, 7 do
    lines[#lines + 1] = string.format("bright%d=%s", i, strip_hash(p.ansi[i + 8]))
  end
  local ui_lines = {
    "",
    "# Selection & UI highlights",
    "selection-foreground=" .. strip_hash(p.fg),
    "selection-background=" .. strip_hash(p.selection_solid),
    "urls=" .. strip_hash(p.accent),
    "jump-labels=" .. strip_hash(p.bg) .. " " .. strip_hash(p.amber),
    "scrollback-indicator=" .. strip_hash(p.bg) .. " " .. strip_hash(p.teal),
    "search-box-no-match=" .. strip_hash(p.fg) .. " " .. strip_hash(p.crimson),
    "search-box-match=" .. strip_hash(p.bg) .. " " .. strip_hash(p.amber),
    "flash=" .. strip_hash(p.amber),
    "",
  }
  for _, l in ipairs(ui_lines) do
    lines[#lines + 1] = l
  end
  write_file(root, "extras/foot/blade-runner.ini", table.concat(lines, "\n"))
end

local M = {}

function M.build(p, root)
  root = root or ROOT
  p = p or dofile(root .. "/lua/blade-runner/palette.lua")
  build_kitty(p, root)
  build_wezterm(p, root)
  build_alacritty(p, root)
  build_warp(p, root)
  build_windows_terminal(p, root)
  build_foot(p, root)
end

if debug.getinfo(3) == nil then
  M.build()
end

return M
