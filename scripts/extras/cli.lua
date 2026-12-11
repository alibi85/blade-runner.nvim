#!/usr/bin/env lua
-- Generate Multiplexers & CLI extras from lua/blade-runner/palette.lua.
-- Usage: nvim --headless -u NONE -l scripts/extras/cli.lua

local function repo_root()
  local src = debug.getinfo(1, "S").source
  if src:sub(1, 1) == "@" then
    src = src:sub(2)
  end
  local dir = src:match("^(.*)[/\\]scripts[/\\]extras[/\\]cli%.lua$")
  if dir and dir ~= "" then
    return dir
  end
  return "."
end

local ROOT = repo_root()
package.path = ROOT .. "/lua/?.lua;" .. ROOT .. "/lua/?/init.lua;" .. package.path

local function mkdir_p(dir)
  if vim and vim.fn and vim.fn.mkdir then
    vim.fn.mkdir(dir, "p")
  else
    os.execute(string.format("mkdir -p %q", dir))
  end
end

local function default_write_file(rel, content)
  local path = ROOT .. "/" .. rel
  local parent = path:match("^(.*)[/\\][^/\\]+$")
  if parent and parent ~= "" then
    mkdir_p(parent)
  end
  local f, err = io.open(path, "w")
  if not f then
    error("failed to write " .. path .. ": " .. tostring(err))
  end
  f:write(content)
  f:close()
end

local M = {}

-- 1. extras/tmux/blade-runner.tmux
function M.build_tmux(p, write_file)
  local lines = {
    "# Blade Runner for tmux",
    "# Generated from lua/blade-runner/palette.lua by scripts/extras/cli.lua — do not edit by hand.",
    "# Usage: source-file /path/to/extras/tmux/blade-runner.tmux",
    "",
    "# Status bar",
    string.format('set -g status-style "bg=%s,fg=%s"', p.bg_dark, p.fg),
    string.format('set -g status-left-style "bg=%s,fg=%s,bold"', p.accent, p.bg_dark),
    string.format('set -g status-right-style "bg=%s,fg=%s"', p.bg_dark, p.fg_muted),
    "",
    "# Window status",
    string.format('set -g window-status-style "bg=%s,fg=%s"', p.bg_dark, p.fg_muted),
    string.format('set -g window-status-current-style "bg=%s,fg=%s,bold"', p.bg_elevated, p.teal),
    string.format('set -g window-status-last-style "bg=%s,fg=%s"', p.bg_dark, p.ice),
    string.format('set -g window-status-activity-style "bg=%s,fg=%s"', p.bg_dark, p.amber),
    string.format('set -g window-status-bell-style "bg=%s,fg=%s,bold"', p.bg_dark, p.cursor),
    "",
    "# Pane borders & pane numbers",
    string.format('set -g pane-border-style "fg=%s"', p.border),
    string.format('set -g pane-active-border-style "fg=%s"', p.accent),
    string.format('set -g display-panes-colour "%s"', p.fg_muted),
    string.format('set -g display-panes-active-colour "%s"', p.teal),
    "",
    "# Copy mode & selection",
    string.format('set -g mode-style "bg=%s,fg=%s,bold"', p.selection, p.amber),
    string.format('set -g copy-mode-match-style "bg=%s,fg=%s"', p.search_bg, p.fg),
    string.format('set -g copy-mode-current-match-style "bg=%s,fg=%s,bold"', p.search_active_bg, p.fg),
    string.format('set -g copy-mode-mark-style "bg=%s,fg=%s,bold"', p.pink, p.bg),
    "",
    "# Messages & command prompt",
    string.format('set -g message-style "bg=%s,fg=%s"', p.bg_elevated, p.teal),
    string.format('set -g message-command-style "bg=%s,fg=%s"', p.bg_elevated, p.amber),
    "",
    "# Menus",
    string.format('set -g menu-style "bg=%s,fg=%s"', p.bg_dark, p.fg),
    string.format('set -g menu-selected-style "bg=%s,fg=%s,bold"', p.selection_solid, p.white),
    string.format('set -g menu-border-style "bg=%s,fg=%s"', p.bg_dark, p.border),
    "",
    "# Clock mode",
    string.format('set -g clock-mode-colour "%s"', p.teal),
    "",
  }
  write_file("extras/tmux/blade-runner.tmux", table.concat(lines, "\n"))
end

-- 2. extras/zellij/blade-runner.kdl
function M.build_zellij(p, write_file)
  local function component(name, spec)
    return table.concat({
      string.format("        %s {", name),
      string.format('            base "%s"', spec.base),
      string.format('            background "%s"', spec.background),
      string.format('            emphasis_0 "%s"', spec.emphasis_0),
      string.format('            emphasis_1 "%s"', spec.emphasis_1),
      string.format('            emphasis_2 "%s"', spec.emphasis_2),
      string.format('            emphasis_3 "%s"', spec.emphasis_3),
      "        }",
    }, "\n")
  end

  local components = {
    {
      "text_unselected",
      {
        base = p.fg,
        background = p.bg_dark,
        emphasis_0 = p.coral,
        emphasis_1 = p.teal,
        emphasis_2 = p.accent,
        emphasis_3 = p.pink,
      },
    },
    {
      "text_selected",
      {
        base = p.fg,
        background = p.selection,
        emphasis_0 = p.gold,
        emphasis_1 = p.ice,
        emphasis_2 = p.teal,
        emphasis_3 = p.pink,
      },
    },
    {
      "ribbon_selected",
      {
        base = p.bg_dark,
        background = p.accent,
        emphasis_0 = p.diff_del_bg,
        emphasis_1 = p.bg,
        emphasis_2 = p.selection,
        emphasis_3 = p.diag_error_bg,
      },
    },
    {
      "ribbon_unselected",
      {
        base = p.fg,
        background = p.bg_elevated,
        emphasis_0 = p.coral,
        emphasis_1 = p.ice,
        emphasis_2 = p.teal,
        emphasis_3 = p.pink,
      },
    },
    {
      "ribbon_hover",
      {
        base = p.white,
        background = p.selection_solid,
        emphasis_0 = p.yellow,
        emphasis_1 = p.teal,
        emphasis_2 = p.ice,
        emphasis_3 = p.cream,
      },
    },
    {
      "table_title",
      {
        base = p.teal,
        background = p.bg_dark,
        emphasis_0 = p.coral,
        emphasis_1 = p.ice,
        emphasis_2 = p.accent,
        emphasis_3 = p.pink,
      },
    },
    {
      "table_cell_selected",
      {
        base = p.fg,
        background = p.selection,
        emphasis_0 = p.gold,
        emphasis_1 = p.ice,
        emphasis_2 = p.teal,
        emphasis_3 = p.pink,
      },
    },
    {
      "table_cell_unselected",
      {
        base = p.fg,
        background = p.bg,
        emphasis_0 = p.coral,
        emphasis_1 = p.ice,
        emphasis_2 = p.teal,
        emphasis_3 = p.pink,
      },
    },
    {
      "list_selected",
      {
        base = p.fg,
        background = p.selection,
        emphasis_0 = p.gold,
        emphasis_1 = p.ice,
        emphasis_2 = p.teal,
        emphasis_3 = p.pink,
      },
    },
    {
      "list_unselected",
      {
        base = p.fg,
        background = p.bg,
        emphasis_0 = p.coral,
        emphasis_1 = p.ice,
        emphasis_2 = p.teal,
        emphasis_3 = p.pink,
      },
    },
    {
      "frame_unselected",
      {
        base = p.border,
        background = p.bg,
        emphasis_0 = p.fg_muted,
        emphasis_1 = p.fg_dim,
        emphasis_2 = p.fg_disabled,
        emphasis_3 = p.gutter,
      },
    },
    {
      "frame_selected",
      {
        base = p.accent,
        background = p.bg,
        emphasis_0 = p.amber,
        emphasis_1 = p.teal,
        emphasis_2 = p.pink,
        emphasis_3 = p.blue,
      },
    },
    {
      "frame_highlight",
      {
        base = p.amber,
        background = p.bg,
        emphasis_0 = p.cursor,
        emphasis_1 = p.gold,
        emphasis_2 = p.teal,
        emphasis_3 = p.pink,
      },
    },
    {
      "exit_code_success",
      {
        base = p.accent,
        background = p.bg,
        emphasis_0 = p.teal,
        emphasis_1 = p.ice,
        emphasis_2 = p.pink,
        emphasis_3 = p.blue,
      },
    },
    {
      "exit_code_error",
      {
        base = p.red,
        background = p.bg,
        emphasis_0 = p.yellow,
        emphasis_1 = p.coral,
        emphasis_2 = p.pink,
        emphasis_3 = p.teal,
      },
    },
  }

  local players = {
    p.cursor,
    p.blue,
    p.teal,
    p.amber,
    p.ice,
    p.coral,
    p.red,
    p.pink,
    p.gold,
    p.accent,
  }

  local ansi_names = {
    { "black", p.ansi[0] },
    { "red", p.ansi[1] },
    { "green", p.ansi[2] },
    { "yellow", p.ansi[3] },
    { "blue", p.ansi[4] },
    { "magenta", p.ansi[5] },
    { "cyan", p.ansi[6] },
    { "white", p.ansi[7] },
    { "bright_black", p.ansi[8] },
    { "bright_red", p.ansi[9] },
    { "bright_green", p.ansi[10] },
    { "bright_yellow", p.ansi[11] },
    { "bright_blue", p.ansi[12] },
    { "bright_magenta", p.ansi[13] },
    { "bright_cyan", p.ansi[14] },
    { "bright_white", p.ansi[15] },
  }

  local lines = {
    "// Blade Runner for Zellij (>= 0.42 component theme format)",
    "// Generated from lua/blade-runner/palette.lua by scripts/extras/cli.lua — do not edit by hand.",
    "// Copy to ~/.config/zellij/themes/blade-runner.kdl and set `theme \"blade-runner\"` in config.kdl.",
    "",
    "themes {",
    "    blade-runner {",
  }

  for _, item in ipairs(components) do
    lines[#lines + 1] = component(item[1], item[2])
  end

  lines[#lines + 1] = "        multiplayer_user_colors {"
  for i, hex in ipairs(players) do
    lines[#lines + 1] = string.format('            player_%d "%s"', i, hex)
  end
  lines[#lines + 1] = "        }"

  lines[#lines + 1] = "        terminal_colors {"
  for _, pair in ipairs(ansi_names) do
    lines[#lines + 1] = string.format('            %s "%s"', pair[1], pair[2])
  end
  lines[#lines + 1] = "        }"

  lines[#lines + 1] = "    }"
  lines[#lines + 1] = "}"
  lines[#lines + 1] = ""

  write_file("extras/zellij/blade-runner.kdl", table.concat(lines, "\n"))
end

-- 3. extras/fzf/blade-runner.sh
function M.build_fzf(p, write_file)
  local color_groups = {
    {
      { "fg", p.fg },
      { "bg", p.bg },
      { "hl", p.teal },
    },
    {
      { "fg+", p.white },
      { "bg+", p.selection },
      { "hl+", p.amber },
    },
    {
      { "info", p.info },
      { "prompt", p.accent },
      { "pointer", p.cursor },
      { "marker", p.pink },
    },
    {
      { "spinner", p.amber },
      { "header", p.gold },
      { "border", p.border },
      { "label", p.teal },
    },
    {
      { "query", p.fg },
      { "gutter", p.bg },
      { "separator", p.border_subtle },
      { "scrollbar", p.border },
    },
  }

  local formatted_groups = {}
  for _, grp in ipairs(color_groups) do
    local parts = {}
    for _, kv in ipairs(grp) do
      parts[#parts + 1] = kv[1] .. ":" .. kv[2]
    end
    formatted_groups[#formatted_groups + 1] = table.concat(parts, ",")
  end

  local lines = {
    "# Blade Runner for fzf",
    "# Generated from lua/blade-runner/palette.lua by scripts/extras/cli.lua — do not edit by hand.",
    "# Source this file in your ~/.bashrc or ~/.zshrc.",
    "",
    'export FZF_DEFAULT_OPTS="${FZF_DEFAULT_OPTS:+$FZF_DEFAULT_OPTS }\\',
    "--color=" .. formatted_groups[1] .. "\\",
  }
  for i = 2, #formatted_groups - 1 do
    lines[#lines + 1] = "," .. formatted_groups[i] .. "\\"
  end
  lines[#lines + 1] = "," .. formatted_groups[#formatted_groups] .. '"'
  lines[#lines + 1] = ""

  write_file("extras/fzf/blade-runner.sh", table.concat(lines, "\n"))
end

-- 4. extras/lazygit/blade-runner.yml
function M.build_lazygit(p, write_file)
  local lines = {
    "# Blade Runner for lazygit",
    "# Generated from lua/blade-runner/palette.lua by scripts/extras/cli.lua — do not edit by hand.",
    "# Merge into your lazygit config.yml or pass via LG_CONFIG_FILE.",
    "",
    "gui:",
    "  theme:",
    "    activeBorderColor:",
    string.format('      - "%s"', p.accent),
    "      - bold",
    "    inactiveBorderColor:",
    string.format('      - "%s"', p.border),
    "    searchingActiveBorderColor:",
    string.format('      - "%s"', p.amber),
    "      - bold",
    "    optionsTextColor:",
    string.format('      - "%s"', p.teal),
    "    selectedLineBgColor:",
    string.format('      - "%s"', p.selection),
    "    inactiveViewSelectedLineBgColor:",
    string.format('      - "%s"', p.bg_highlight),
    "    cherryPickedCommitBgColor:",
    string.format('      - "%s"', p.selection_solid),
    "    cherryPickedCommitFgColor:",
    string.format('      - "%s"', p.white),
    "    markedBaseCommitBgColor:",
    string.format('      - "%s"', p.amber),
    "    markedBaseCommitFgColor:",
    string.format('      - "%s"', p.bg),
    "    unstagedChangesColor:",
    string.format('      - "%s"', p.red),
    "    defaultFgColor:",
    string.format('      - "%s"', p.fg),
    "",
  }
  write_file("extras/lazygit/blade-runner.yml", table.concat(lines, "\n"))
end

-- 5. extras/delta/blade-runner.gitconfig
function M.build_delta(p, write_file)
  local lines = {
    "# Blade Runner for delta (git-delta)",
    "# Generated from lua/blade-runner/palette.lua by scripts/extras/cli.lua — do not edit by hand.",
    "# Include in ~/.gitconfig via:",
    "#   [include]",
    "#       path = /path/to/extras/delta/blade-runner.gitconfig",
    "#   [delta]",
    "#       features = blade-runner",
    "",
    '[delta "blade-runner"]',
    "    dark = true",
    string.format('    plus-style = "syntax %s"', p.diff_add_bg),
    string.format('    plus-non-emph-style = "syntax %s"', p.diff_add_bg),
    string.format('    plus-emph-style = "syntax %s"', p.diff_word_add_bg),
    string.format('    plus-empty-line-marker-style = "normal %s"', p.diff_add_bg),
    string.format('    minus-style = "syntax %s"', p.diff_del_bg),
    string.format('    minus-non-emph-style = "syntax %s"', p.diff_del_bg),
    string.format('    minus-emph-style = "syntax %s"', p.diff_word_del_bg),
    string.format('    minus-empty-line-marker-style = "normal %s"', p.diff_del_bg),
    "    zero-style = syntax",
    string.format('    whitespace-error-style = "%s reverse"', p.error),
    string.format('    commit-style = "%s bold"', p.gold),
    string.format('    commit-decoration-style = "%s box"', p.border),
    string.format('    file-style = "%s bold"', p.teal),
    string.format('    file-decoration-style = "%s ul"', p.border),
    string.format('    hunk-header-style = "file line-number syntax %s"', p.bg_elevated),
    string.format('    hunk-header-file-style = "%s bold"', p.ice),
    string.format('    hunk-header-line-number-style = "%s bold"', p.amber),
    string.format('    hunk-header-decoration-style = "%s box"', p.border),
    "    line-numbers = true",
    string.format('    line-numbers-left-style = "%s"', p.gutter),
    string.format('    line-numbers-right-style = "%s"', p.gutter),
    string.format('    line-numbers-zero-style = "%s"', p.fg_dim),
    string.format('    line-numbers-plus-style = "%s"', p.accent),
    string.format('    line-numbers-minus-style = "%s"', p.crimson),
    string.format(
      '    blame-palette = "%s %s %s %s %s"',
      p.bg,
      p.bg_elevated,
      p.bg_highlight,
      p.border_subtle,
      p.border
    ),
    string.format('    merge-conflict-ours-diff-header-style = "%s bold %s"', p.teal, p.diff_add_bg),
    string.format('    merge-conflict-ours-diff-header-decoration-style = "%s box"', p.accent),
    string.format('    merge-conflict-theirs-diff-header-style = "%s bold %s"', p.pink, p.diff_del_bg),
    string.format('    merge-conflict-theirs-diff-header-decoration-style = "%s box"', p.crimson),
    "",
  }
  write_file("extras/delta/blade-runner.gitconfig", table.concat(lines, "\n"))
end

-- 6. extras/btop/blade-runner.theme
function M.build_btop(p, write_file)
  local entries = {
    { "Main background, empty for terminal default, need to be empty if you want transparent background", "main_bg", p.bg },
    { "Main text color", "main_fg", p.fg },
    { "Title color for boxes", "title", p.teal },
    { "Highlight color for keyboard shortcuts", "hi_fg", p.cursor },
    { "Background color of selected item in processes box", "selected_bg", p.selection },
    { "Foreground color of selected item in processes box", "selected_fg", p.white },
    { "Color of inactive/disabled text", "inactive_fg", p.fg_dim },
    { "Color of text appearing on top of graphs, i.e uptime and current network graph scaling", "graph_text", p.fg_muted },
    { "Background color of the percentage meters", "meter_bg", p.indent },
    { "Misc colors for processes box including mini cpu graphs, details memory graph and details status text", "proc_misc", p.ice },
    { "CPU, Memory, Network, Proc box outline colors", "cpu_box", p.accent },
    { nil, "mem_box", p.blue },
    { nil, "net_box", p.pink },
    { nil, "proc_box", p.gold },
    { "Box divider line and small boxes line color", "div_line", p.border },
    { "Temperature graph colors", "temp_start", p.teal },
    { nil, "temp_mid", p.amber },
    { nil, "temp_end", p.error },
    { "CPU graph colors", "cpu_start", p.accent },
    { nil, "cpu_mid", p.amber },
    { nil, "cpu_end", p.cursor },
    { "Mem/Disk free meter", "free_start", p.accent },
    { nil, "free_mid", p.teal },
    { nil, "free_end", p.ice },
    { "Mem/Disk cached meter", "cached_start", p.ansi[4] },
    { nil, "cached_mid", p.blue },
    { nil, "cached_end", p.ice },
    { "Mem/Disk available meter", "available_start", p.amber },
    { nil, "available_mid", p.gold },
    { nil, "available_end", p.cream },
    { "Mem/Disk used meter", "used_start", p.coral },
    { nil, "used_mid", p.red },
    { nil, "used_end", p.crimson },
    { "Download graph colors", "download_start", p.ansi[4] },
    { nil, "download_mid", p.accent },
    { nil, "download_end", p.teal },
    { "Upload graph colors", "upload_start", p.pink },
    { nil, "upload_mid", p.cursor },
    { nil, "upload_end", p.crimson },
    { "Process box color gradient for threads, mem and cpu usage", "process_start", p.teal },
    { nil, "process_mid", p.amber },
    { nil, "process_end", p.red },
    { "Process follow & pause indicators", "proc_pause_bg", p.diff_word_del_bg },
    { nil, "proc_follow_bg", p.selection_solid },
    { nil, "proc_banner_bg", p.bg_elevated },
    { nil, "proc_banner_fg", p.teal },
    { nil, "followed_bg", p.selection },
    { nil, "followed_fg", p.white },
  }

  local lines = {
    "# Blade Runner for btop",
    "# Generated from lua/blade-runner/palette.lua by scripts/extras/cli.lua — do not edit by hand.",
    "# Copy to ~/.config/btop/themes/blade-runner.theme and select it in btop options.",
  }

  for _, item in ipairs(entries) do
    local comment, key, hex = item[1], item[2], item[3]
    if comment then
      lines[#lines + 1] = ""
      lines[#lines + 1] = "# " .. comment
    end
    lines[#lines + 1] = string.format('theme[%s]="%s"', key, hex)
  end
  lines[#lines + 1] = ""

  write_file("extras/btop/blade-runner.theme", table.concat(lines, "\n"))
end

function M.build(palette, write_file)
  local p = palette or require("blade-runner.palette")
  local wf = write_file or default_write_file
  M.build_tmux(p, wf)
  M.build_zellij(p, wf)
  M.build_fzf(p, wf)
  M.build_lazygit(p, wf)
  M.build_delta(p, wf)
  M.build_btop(p, wf)
end

-- Execute directly when invoked via `nvim --headless -u NONE -l scripts/extras/cli.lua`
if debug.getinfo(3) == nil then
  M.build()
end

return M
