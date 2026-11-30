local M = {}

function M.get(c)
  return {
    TelescopeNormal = { fg = c.fg, bg = c.bg_dark },
    TelescopeBorder = { fg = c.border, bg = c.bg_dark },
    TelescopeTitle = { fg = c.teal, bg = c.bg_dark, bold = true },
    TelescopePromptNormal = { fg = c.fg, bg = c.bg_elevated },
    TelescopePromptBorder = { fg = c.border, bg = c.bg_elevated },
    TelescopePromptTitle = { fg = c.pink, bg = c.bg_elevated, bold = true },
    TelescopePromptPrefix = { fg = c.cursor, bg = c.bg_elevated },
    TelescopeSelection = { fg = c.fg, bg = c.bg_highlight },
    TelescopeSelectionCaret = { fg = c.cursor, bg = c.bg_highlight },
    TelescopeMatching = { fg = c.amber, bold = true },
  }
end

return M
