local M = {}

function M.get(c, opts)
  local bg_dark = opts.transparent and "NONE" or c.bg_dark

  return {
    NeoTreeNormal = { fg = c.fg, bg = bg_dark },
    NeoTreeNormalNC = { fg = c.fg, bg = bg_dark },
    NeoTreeWinSeparator = { fg = c.border_subtle, bg = bg_dark },
    NeoTreeDirectoryName = { fg = c.teal },
    NeoTreeDirectoryIcon = { fg = c.teal },
    NeoTreeGitAdded = { fg = c.accent },
    NeoTreeGitModified = { fg = c.amber },
    NeoTreeGitDeleted = { fg = c.crimson },
    NeoTreeGitUntracked = { fg = c.teal },
    NeoTreeGitConflict = { fg = c.cursor },
  }
end

return M
