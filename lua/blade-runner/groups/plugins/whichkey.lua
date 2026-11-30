local M = {}

function M.get(c)
  return {
    WhichKey = { fg = c.teal },
    WhichKeyGroup = { fg = c.pink },
    WhichKeyDesc = { fg = c.fg },
    WhichKeySeparator = { fg = c.fg_dim },
    WhichKeyFloat = { bg = c.bg_dark },
    WhichKeyBorder = { fg = c.border, bg = c.bg_dark },
  }
end

return M
