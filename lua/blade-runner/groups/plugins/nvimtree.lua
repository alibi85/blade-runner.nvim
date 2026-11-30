local M = {}

function M.get(c, opts)
  local bg_dark = opts.transparent and "NONE" or c.bg_dark

  return {
    NvimTreeNormal = { fg = c.fg, bg = bg_dark },
    NvimTreeWinSeparator = { fg = c.border_subtle, bg = bg_dark },
    NvimTreeFolderName = { fg = c.teal },
    NvimTreeFolderIcon = { fg = c.teal },
    NvimTreeGitNew = { fg = c.accent },
    NvimTreeGitDirty = { fg = c.amber },
    NvimTreeGitDeleted = { fg = c.crimson },
  }
end

return M
